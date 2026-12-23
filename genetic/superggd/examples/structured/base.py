from enum import StrEnum
from abc import ABC


# We need to define configurable parts of each primitive

class GPrimitives(StrEnum):
    """Grammar primitives"""
    SCALAR: "scalar"

    KV: "kv"  # key-value pair
    KEY: "key"
    VALUE: "value"
    ATTRS: "attrs"  # optional attributes (XML-like)

    # Containers
    KV_SEQ: "kv_seq"  # key-value sequence (map, dict, hashtable)
    VALUE_SEQ: "value_seq"  # value sequence (array, list)


class GTerms(StrEnum):
    """Configurable terms inside grammar definitions. This enum is used for setting custom values to styles"""
    pass  # Note: this is the base enum class


class KVTerms(GTerms):
    # KV terms
    KV_START: "kv_start" # prefix
    # (key placeholder)
    KV_SEP: "kv_sep"    # key separator (:, =)
    # (value placeholder)
    KV_END: "kv_end"    # postfix


class SeqTerms(GTerms):
    # SEQ terms
    SEQ_START: "seq_start"  # prefix
    SEQ_SEP: "seq_sep"  # separator
    SEQ_END: "seq_end"  # postfix, ending



class GTokens(StrEnum):
    """Various grammar tokens"""
    NEWLINE = "newline"
    WS = "ws"  # whitespace
    STRONG_WS = "strong_ws"  # whitespace, cannot be empty


# Style class definitions
# =======================


class StyleParam:
    # TODO implement the abstract class


class GStyle(ABC):
    @abstractmethod
    def register_params(search_space) -> StyleParam:
        """Must return the list of style params"""
        return NotImplemented

    @abstractmethod
    def get(base_params, style_params, base_terms) -> GTermsList:  # TODO figure out how do we actually set params. Do we do this using a list of strings and placeholders (for elements)? How do we then handle default styles?
        """Returns its value based on """
        return NotImplemented
