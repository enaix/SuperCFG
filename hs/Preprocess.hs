-- | Various components needed by the parser

module Preprocess where

import Base

-- Most of the functions can be implemented faster using a hashtable

-- Get nterm rules by nterm name
nterm2RuleDef :: EBNF -> NTermType -> Symbol
nterm2RuleDef (RulesDef ((Define (x, rules)), next)) nt | x == nt   = rules
                                                        | otherwise = getRuleDef next nt
nterm2RuleDef End _ = undefined


doGetRuleTerms :: Symbol -> [TermType] -> [TermType]
-- doGetRuleTerms s terms | isBinaryOp s = doGetRuleTerms (fst s) ++ doGetRuleTerms (snd s)
--                        | otherwise  = terms ++ s
doGetRuleTerms (Term s) terms = terms ++ s
-- ...



-- Get all terminals of a rule
getRuleTerms :: Rule -> [TermType]
getRuleTerms (Define (_, s)) = doGetRuleTerms s []




-- TODO Map a term to the list of types where it's present

-- getTermTypes :: EBNF -> TermType -> [NTermType]
-- getTermTypes
