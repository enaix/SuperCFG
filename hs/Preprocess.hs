-- | Various components needed by the parser. Check cfg/preprocess.h

module Preprocess where

import Base

import Data.List
import Data.Maybe
import Data.Map (Map)
import qualified Data.Map.Strict as Map

-- Most of the functions can be implemented faster using a hashtable

-- Get nterm rules by nterm name
nterm2def :: RulesDef -> NTermT -> Symbol
nterm2def rules s = rhs . fromJust $ find (\r -> (lhs r) == s) rules


-- Get rule names
nterms :: RulesDef -> [NTermT]
nterms rules = map lhs rules



doGetRuleTerms :: Symbol -> [TermT]
doGetRuleTerms (Term t)         = [t]
doGetRuleTerms (Unary _ s)      = doGetRuleTerms s
doGetRuleTerms (Binary _ l r)   = doGetRuleTerms l ++ doGetRuleTerms r
doGetRuleTerms _                = []

doGetRuleNTerms :: Symbol -> [NTermT]
doGetRuleNTerms (NTerm t)         = [t]
doGetRuleNTerms (Unary _ s)       = doGetRuleNTerms s
doGetRuleNTerms (Binary _ l r)    = doGetRuleNTerms l ++ doGetRuleNTerms r
doGetRuleNTerms _                 = []

-- Get all unique terminals of a rule
getRuleTerms :: Rule -> [TermT]
getRuleTerms rule = nub . doGetRuleTerms . rhs $ rule

-- Get all unique nonterminals of a rule
getRuleNTerms :: Rule -> [NTermT]
getRuleNTerms rule = nub . doGetRuleNTerms . rhs $ rule



-- Build a mapping between the term and its related rules
doBuildTermTypesMap :: RulesDef -> [(TermT, NTermT)]
doBuildTermTypesMap rules = concatMap (\x -> zip (fst x) (repeat $ snd x)) $ zip (map getRuleTerms rules) (nterms rules)

-- Build a mapping between the nterm and its related rules
doBuildNTermTypesMap :: RulesDef -> [(NTermT, NTermT)]
doBuildNTermTypesMap rules = concatMap (\x -> zip (fst x) (repeat $ snd x)) $ zip (map getRuleNTerms rules) (nterms rules)


-- This implementation is inefficient, we could use a hashtable here

-- Map a term to the list of types where it's present
termTypesMap :: RulesDef -> Map TermT [NTermT]
termTypesMap rules = Map.fromListWith (++) [(t, [nt]) | (t, nt) <- doBuildTermTypesMap rules]

-- Map a nterm to the list of types where it's present
ntermTypesMap :: RulesDef -> Map NTermT [NTermT]
ntermTypesMap rules = Map.fromListWith (++) [(n, [nt]) | (n, nt) <- doBuildNTermTypesMap rules]



-- Build a primitive tokenizer

-- ugly version
tokenize :: Map TermT [NTermT] -> String -> Maybe [Token]
tokenize m s = traverse step (fmap (TermT . (: [])) s) where
  step x = do
      nts <- Map.lookup x m
      pure (Token (GTerm x) nts [])

-- tokenize :: Map TermT [NTermT] -> String -> [Token]
-- tokenize m s = fmap (TermT . (: [])) s >>= \x -> [Token (GTerm x) (fromJust $ Map.lookup x m) []]
