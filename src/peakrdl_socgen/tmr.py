# SPDX-License-Identifier: GPL-3.0-only
# Copyright (c) 2025 CERN
#
# Please retain this header in all redistributions and modifications of the code.

from dataclasses import dataclass, field
from typing import Dict, List, Optional
import logging

from systemrdl import RDLCompiler
from systemrdl.component import Addrmap, Signal as SignalComponent
from systemrdl.node import AddrmapNode
from systemrdl.rdltypes import ArrayedType
from systemrdl.rdltypes.user_enum import UserEnum
from systemrdl.rdltypes.user_struct import UserStruct
from systemrdl.udp import UDPDefinition

from .intf import IntfPort

# Logger generation for tmr module
tmr_logger = logging.getLogger("tmr_logger")
# Console handler
ch = logging.StreamHandler()
# create formatter and add it to the handlers
formatter = logging.Formatter('%(name)s - %(levelname)s: %(message)s')
ch.setFormatter(formatter)
# add the handlers to the logger
tmr_logger.addHandler(ch)
# Set for more verbosity
tmr_logger.setLevel(logging.INFO)

# Suffixes appended to each copy of a triplicated signal (TMRG convention)
TMR_COPIES = ("A", "B", "C")


class TriplicateUdp(UDPDefinition):
    """Set to false on a signal to keep a single copy of it in TMR mode, instead of the A, B, and C copies."""
    name = "triplicate"
    valid_components = {SignalComponent}
    valid_type = bool


class TmrNativeUdp(UDPDefinition):
    """Set to true on an addrmap leaf that is already TMR to instantiate it as written in TMR mode, instead of
    replacing it by its TMR definition."""
    name = "tmr_native"
    valid_components = {Addrmap}
    valid_type = bool


class TmrTypeUdp(UDPDefinition):
    """Overrides the TMR type name of an addrmap instance (default: <type_name><suffix>)."""
    name = "tmr_type"
    valid_components = {Addrmap}
    valid_type = str


class TmrIntfUdp(UDPDefinition):
    """Set on a <type>_intf_node to name the struct of its TMR counterpart interface."""
    name = "tmr_intf"
    valid_components = {Addrmap}
    valid_type = str


class TmrIntfParamsUdp(UDPDefinition):
    """Set on an addrmap instance to give the TMR interface struct members without non-TMR counterpart
    (e.g., '{"apb_rt_intf.SECDED_DATA=1"}) of its interfaces and of the ones of its descendants."""
    name = "tmr_intf_params"
    valid_components = {Addrmap}
    valid_type = ArrayedType(str)


TMR_UDPS = [TriplicateUdp, TmrNativeUdp, TmrTypeUdp, TmrIntfUdp, TmrIntfParamsUdp]

# Interface struct whose members (modport, prefix, cap, regex) name the ports of a module, the members added by
# the derived interface structs (e.g., SECDED_DATA, DATA_WIDTH) are the protocol parameters
NAMING_INTF_STRUCT = "base_intf"


def parse_intf_params(params: List[str], source: str) -> Dict[str, Dict[str, str]]:
    """Parses a list of TMR_INTF.MEMBER=VALUE strings into {TMR_INTF: {MEMBER: VALUE}}."""
    intf_params: Dict[str, Dict[str, str]] = {}
    for param in params:
        name, sep, value = param.partition("=")
        tmr_intf, dot, member = name.strip().partition(".")
        value = value.strip()
        if not sep or not dot or not tmr_intf or not member or not value:
            raise ValueError(f"Invalid TMR interface parameter '{param}' ({source}). Use TMR_INTF.MEMBER=VALUE.")
        intf_params.setdefault(tmr_intf, {})[member] = value
    return intf_params


def register_tmr_udps(rdlc: RDLCompiler) -> None:
    """Registers the TMR properties as soft UDPs (active only if declared in the RDL sources)."""
    for udp in TMR_UDPS:
        rdlc.register_udp(udp)


@dataclass
class TmrConfig:
    """Options of the TMR mode passed from the command line to the exporter."""
    # Compiler holding every input file, i.e., the non-TMR and the TMR definitions
    design_rdlc: RDLCompiler
    # Suffix appended to the non-TMR type names
    suffix: str = "TMR"
    # User mapping from non-TMR to TMR interface struct names (overrides the tmr_intf property)
    intf_map: Dict[str, str] = field(default_factory=dict)
    # User values of the TMR interface struct members without non-TMR counterpart (overrides the default value
    # of the TMR interface node), e.g., {'apb_rt_intf': {'SECDED_DATA': '1'}}
    intf_params: Dict[str, Dict[str, str]] = field(default_factory=dict)


class TmrContext:
    """Derives the TMR view of a design described once, without TMR, in SystemRDL.

    - Leaf modules are replaced by their TMR definition (<type_name><suffix> or tmr_type)
      elaborated with the same parameters. Their interfaces take the protocol members (e.g., SECDED_DATA)
      of the parent subsystem interface of the same TMR type, if any.
    - Leaf modules with 'tmr_native = true' are already TMR and are instantiated as written.
    - Subsystem signals are triplicated (A, B, C) unless 'triplicate = false' is set.
    - Subsystem interfaces are mapped to their TMR counterpart declared with the 'tmr_intf'
      property of the interface node (e.g., obi_intf -> obiTMR_intf). The TMR interface members without
      non-TMR counterpart (e.g., SECDED_DATA) take the default value of the TMR interface node, unless set
      by the user (--tmr-intf-param option or tmr_intf_params property).
    """
    def __init__(self, config: TmrConfig, glue_rdlc: RDLCompiler):
        self.design_rdlc = config.design_rdlc
        self.suffix = config.suffix
        self.glue_rdlc = glue_rdlc

        # Non-TMR to TMR interface struct names, e.g., {'obi_intf': 'obiTMR_intf'}
        self.intf_map = self._getIntfMap(config.intf_map)
        # TMR to non-TMR interface struct names, an interface kept as is in TMR (e.g., apb_rt_intf) is the
        # non-TMR one only if no other interface is mapped to it (e.g., apb_intf -> apb_rt_intf)
        self.base_intf_map: Dict[str, str] = {}
        for base, tmr in self.intf_map.items():
            if self.base_intf_map.get(tmr, tmr) == tmr:
                self.base_intf_map[tmr] = base

        self._default_node_cache: Dict[str, AddrmapNode] = {}
        self._tmr_intf_defaults_cache: Dict[str, Dict] = {}
        self._node_intf_params_cache: Dict[str, Dict[str, Dict]] = {}

        # User values of the TMR interface struct members given on the command line, used by every subsystem
        # unless overridden by the tmr_intf_params property, e.g., {'apb_rt_intf': {'SECDED_DATA': 1}}
        self.intf_params = self._convertIntfParams(config.intf_params, "--tmr-intf-param")
        if self.intf_params:
            tmr_logger.info(f"TMR interface parameters (--tmr-intf-param): {self.intf_params}")

    def _getIntfMap(self, user_map: Dict[str, str]) -> Dict[str, str]:
        """Returns the interface mapping declared on the interface nodes and overridden by the user one."""
        intf_map = {}
        for name in self.glue_rdlc.root.comp_defs:
            if not name.endswith("_intf_node"):
                continue
            node = self.glue_rdlc.elaborate(top_def_name=name, inst_name=name).get_child_by_name(name)
            tmr_intf = node.get_property("tmr_intf", default=None)
            if tmr_intf:
                intf_map[name.replace("_node", "")] = tmr_intf
        intf_map.update(user_map)
        tmr_logger.info(f"TMR interface mapping: {intf_map}")
        return intf_map

    def _getTmrIntfDefaults(self, tmr_intf: str) -> Dict:
        """Returns the default member values of a TMR interface struct, i.e., the ones of its interface node."""
        if tmr_intf not in self._tmr_intf_defaults_cache:
            tmr_node_name = tmr_intf + "_node"
            if tmr_node_name not in self.glue_rdlc.root.comp_defs:
                raise ValueError(f"TMR interface node '{tmr_node_name}' not found, make sure its SystemRDL file is listed.")
            tmr_node = self.glue_rdlc.elaborate(top_def_name=tmr_node_name, inst_name=tmr_node_name).get_child_by_name(tmr_node_name)
            self._tmr_intf_defaults_cache[tmr_intf] = tmr_node.get_property("intf_inst")._values
        return self._tmr_intf_defaults_cache[tmr_intf]

    def _convertIntfParams(self, user_params: Dict[str, Dict[str, str]], source: str) -> Dict[str, Dict]:
        """Returns the user values of the TMR interface struct members, converted to the type of their default value."""
        tmr_intfs = set(self.intf_map.values())
        intf_params: Dict[str, Dict] = {}
        for tmr_intf, members in user_params.items():
            if tmr_intf not in tmr_intfs:
                raise ValueError(f"No interface is mapped to {tmr_intf}, its members cannot be set ({source}, "
                                 f"TMR interfaces: {sorted(tmr_intfs)}).")
            defaults = self._getTmrIntfDefaults(tmr_intf)
            for member, value in members.items():
                if member not in defaults:
                    raise ValueError(f"{tmr_intf} has no member {member} ({source}, members: {list(defaults.keys())}).")
                intf_params.setdefault(tmr_intf, {})[member] = self._convertValue(defaults[member], value)
        return intf_params

    def getNodeIntfParams(self, node: Optional[AddrmapNode]) -> Dict[str, Dict]:
        """Returns the user values of the TMR interface struct members applying to the interfaces of a subsystem.

        The command line values (--tmr-intf-param) are overridden by the tmr_intf_params property of the
        subsystem ancestors, from the top down to the subsystem itself.
        """
        if not isinstance(node, AddrmapNode):
            return self.intf_params
        path = node.get_path()
        if path not in self._node_intf_params_cache:
            params = {k: dict(v) for k, v in self.getNodeIntfParams(node.parent).items()}
            node_params = node.get_property("tmr_intf_params", default=None)
            if node_params:
                source = f"tmr_intf_params of {path}"
                converted = self._convertIntfParams(parse_intf_params(node_params, source), source)
                for tmr_intf, members in converted.items():
                    params.setdefault(tmr_intf, {}).update(members)
                tmr_logger.info(f"TMR interface parameters ({source}): {converted}")
            self._node_intf_params_cache[path] = params
        return self._node_intf_params_cache[path]

    @staticmethod
    def _convertValue(default, value: str):
        """Converts a command line value to the type of the default value of the struct member."""
        if isinstance(default, bool):   # Bool is subclass of int, need to check first
            if value.lower() not in ("true", "false", "1", "0"):
                raise ValueError(f"Invalid boolean value: {value}")
            return value.lower() in ("true", "1")
        if isinstance(default, int):
            return int(value, 0)
        if isinstance(default, str):
            return value
        if isinstance(default, UserEnum):
            enum_name = value.split("::")[-1]
            try:
                return type(default)[enum_name]
            except KeyError:
                raise ValueError(f"Invalid {type(default).__name__} value: {value}") from None
        raise ValueError(f"Unsupported member type {type(default).__name__} for value {value}")

    @staticmethod
    def isTriplicated(node) -> bool:
        """Returns False if the signal node is explicitly kept as a single copy."""
        return node.get_property("triplicate", default=True) is not False

    @staticmethod
    def isTmrNative(node) -> bool:
        """Returns True if the addrmap leaf node is already TMR and is instantiated as written."""
        return node.get_property("tmr_native", default=False) is True

    def getTypeName(self, node: AddrmapNode) -> str:
        """Returns the TMR type name of an addrmap node."""
        tmr_type = node.get_property("tmr_type", default=None)
        if tmr_type:
            return tmr_type
        base_name = node.orig_type_name if node.orig_type_name is not None else node.inst_name
        return base_name + self.suffix

    def getBaseIntfNodeType(self, intf_node_type: str) -> str:
        """Returns the non-TMR interface node type of an interface node type (e.g., obiTMR_intf_node -> obi_intf_node)."""
        intf_type = intf_node_type.replace("_node", "")
        return self.base_intf_map.get(intf_type, intf_type) + "_node"

    def _getDefaultNode(self, type_name: str) -> AddrmapNode:
        """Returns a component definition elaborated with its default parameters."""
        if type_name not in self._default_node_cache:
            if type_name not in self.design_rdlc.root.comp_defs:
                raise ValueError(f"TMR definition '{type_name}' not found, make sure the TMR IP SystemRDL files are listed.")
            node = self.design_rdlc.elaborate(top_def_name=type_name, inst_name=type_name).get_child_by_name(type_name)
            self._default_node_cache[type_name] = node
        return self._default_node_cache[type_name]

    @staticmethod
    def getProtocolMembers(intf_struct: UserStruct) -> List[str]:
        """Returns the protocol members of an interface struct, i.e., the ones not naming the module ports."""
        naming_members = set()
        for cls in type(intf_struct).__mro__:
            if cls.__name__ == NAMING_INTF_STRUCT:
                naming_members = set(cls._members.keys())
                break
        return [k for k in intf_struct._members.keys() if k not in naming_members]

    def _getParentIntfParams(self, base_node: AddrmapNode, type_name: str) -> Dict[str, UserStruct]:
        """Returns the interface parameters of a TMR definition matching the TMR interface of the parent subsystem.

        The TMR leaf modules are connected to the parent interconnect without adapters, so the protocol members of
        their interface (e.g., SECDED_DATA, DATA_WIDTH) are the ones of the parent interface of the same TMR type.
        The naming members (modport, prefix, ...) describe the TMR module ports and keep their default value.
        """
        parent_intfs: Dict[str, List[UserStruct]] = {}
        for intf_struct in base_node.parent.get_property("ifports", default=[]):
            tmr_struct = self.getIntfStruct(intf_struct, base_node.parent)
            parent_intfs.setdefault(tmr_struct.__class__.__name__, []).append(tmr_struct)

        params = {}
        for p in self._getDefaultNode(type_name).inst.parameters:
            default = p.get_value()
            if not isinstance(default, UserStruct):
                continue
            struct_type = default.__class__.__name__
            matches = parent_intfs.get(struct_type, [])
            if not matches:
                continue
            if len(matches) > 1:
                raise ValueError(f"Parameter {p.name} of {type_name} ({base_node.get_path()}) matches several "
                                 f"{struct_type} interfaces of {base_node.parent.get_path()}, cannot select one.")
            protocol_members = self.getProtocolMembers(default)
            parent_values = matches[0]._values
            intf_dict = {k: parent_values[k] if k in protocol_members else v for k, v in default._values.items()}
            # Built directly (not evaluated from a string) to keep the escaped string members (e.g., regex) as is
            params[p.name] = type(default)(intf_dict)
        return params

    def getLeafNode(self, base_node: AddrmapNode) -> AddrmapNode:
        """Returns the TMR definition of a leaf module elaborated with the parameters of its non-TMR instance."""
        type_name = self.getTypeName(base_node)
        tmr_param_names = [p.name for p in self._getDefaultNode(type_name).inst.parameters]

        params = {}
        for p in base_node.inst.parameters:
            value = p.get_value()
            # The TMR definition keeps its own interface (e.g., apb_rt_intf instead of apb_intf)
            if isinstance(value, UserStruct) or (isinstance(value, list) and value and isinstance(value[0], UserStruct)):
                continue
            if p.name in tmr_param_names:
                params[p.name] = value
            else:
                tmr_logger.debug(f"Parameter {p.name} of {base_node.get_path()} does not exist in {type_name}, skipped.")

        # Except for the protocol members of the interfaces matching the parent subsystem ones
        params.update(self._getParentIntfParams(base_node, type_name))

        root = self.design_rdlc.elaborate(top_def_name=type_name, inst_name=base_node.inst_name, parameters=params)
        return root.get_child_by_name(base_node.inst_name)

    def getIntfStruct(self, intf_struct: UserStruct, node: Optional[AddrmapNode] = None) -> UserStruct:
        """Returns the TMR counterpart of a non-TMR interface struct value of a subsystem (node).

        Members with the same name are copied, members only existing in the TMR struct get the user value
        (see getNodeIntfParams) or the default value of the TMR interface node, and members only existing in
        the non-TMR struct are dropped.
        """
        base_type = intf_struct.__class__.__name__
        # Interconnect port structs (e.g., obi_intc) extend the interface ones (e.g., obi_intf)
        is_intc = base_type.endswith("_intc")
        base_intf = base_type.replace("_intc", "_intf") if is_intc else base_type
        if base_intf not in self.intf_map:
            raise ValueError(f"No TMR interface declared for {base_intf}, set 'tmr_intf' on {base_intf}_node or use --intf-map.")
        tmr_intf = self.intf_map[base_intf]

        # Default member values of the TMR interface struct, overridden by the user ones
        user_params = self.getNodeIntfParams(node).get(tmr_intf, {})
        for member in user_params:
            if member in intf_struct._values:
                tmr_logger.debug(f"{tmr_intf} member {member} is set by the {base_type} description, "
                                 f"the TMR interface parameter is ignored.")
        tmr_defaults = {**self._getTmrIntfDefaults(tmr_intf), **user_params}

        values = {k: intf_struct._values.get(k, v) for k, v in tmr_defaults.items()}
        tmr_type = tmr_intf
        if is_intc:
            values['N_PORTS'] = intf_struct._values['N_PORTS']
            tmr_type = tmr_intf.replace("_intf", "_intc")

        return self.glue_rdlc.eval(IntfPort.get_intf_param_string(intf_type=tmr_type, intf_dict=values))
