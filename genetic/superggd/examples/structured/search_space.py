from .base import *


# Search space definitions

SEQ_SEP_TYPE_DEFAULT = {
    "comma": ',',
    "symbolic_any": [',', ';'],  # a list means alternation (ANY may appear in the grammar)
    "newline": GTokens.NEWLINE,
    "strong_ws": GTokens.STRONG_WS
}


SEQ_STYLES_DEFAULT = {
    "empty": {GTerms.SEQ_START: '', GTerms.SEQ_END: ''}  # notice: we do not set the separator
}

# TODO change this code
KV_STYLES_DEFAULT = {
    # We may want to handle g.kv_has_ending or g.kv_has_attrs in a special way
    # KV_SEP_PRE is kinda broken, what if we have a different SEP
    "header": lambda kv_has_endings, kv_has_attrs: {GTerms.KV_START: "", GTerms.KV_SEP_PRE: "BEGIN"}  # TODO figure out if it's ok or not, set ws param (and move this to a class)
}
