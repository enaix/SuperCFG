# StructuredOptim framework

StructuredOptim class uses SuperGGD primitives for the genetic search

## Grammar primitives

JSON, XML, TOML can be split into primitive blocks:

- SCALAR: quoted string or a number
- KV: key-value pair, is configured using styles
- KEY: usually identical to a SCALAR
- VALUE: either a top-level nonterminal (like in JSON, TOML) or mixed text with KV, KV or SEQ(KV) in XML (depends on xml DOCTYPE)
- SEQ(KV): a sequence of key-value pairs, is effectively a mapping
- SEQ(VALUE): an array

There may be mixed variants of sequences like SEQ(KV, VALUE), but we do not handle them right now

## Grammar terms


