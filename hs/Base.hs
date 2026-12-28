-- |Base type definitions

-- Only needed for NFData for accurate execution time calculation. Comment out NFData derivations and uncomment the ones below to disable
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}

module Base where

import Data.Tree (Tree(..), drawTree)
import Control.DeepSeq (NFData)
import GHC.Generics (Generic)

newtype TermT = TermT String
  -- We do not implement TermsRange yet
  deriving (Eq, Ord, Show, Generic, NFData)
--   deriving (Eq, Ord, Show)

newtype NTermT = NTermT String
  deriving (Eq, Ord, Show, Generic, NFData)
--   deriving (Eq, Ord, Show)

data UnaryOp = Optional | Repeat | Group
  deriving (Eq, Ord, Show)

data BinaryOp = Concat | Alter
  deriving (Eq, Ord, Show)

-- We implement operands with multiple values implicitly using currying
data Symbol = Term TermT | NTerm NTermT | Unary UnaryOp Symbol | Binary BinaryOp Symbol Symbol
  -- Comment, SpecialSeq, Except and End operators are omitted due to redundancy or missing implementation
  deriving (Eq, Ord, Show)


-- We define rules and rule definitions separately, so that there is less confusion

data Rule = Define {lhs :: NTermT, rhs :: Symbol}
  deriving (Eq, Ord, Show)

type RulesDef = [Rule]

-- This is enough for defining EBNFs!

-- Helper functions:
mkTerm :: String -> Symbol
mkTerm s = Term (TermT s)

mkNTerm :: String -> Symbol
mkNTerm s = NTerm (NTermT s)

mkOptional :: Symbol -> Symbol
mkOptional s = Unary Optional s

mkRepeat :: Symbol -> Symbol
mkRepeat s = Unary Repeat s

mkGroup :: Symbol -> Symbol
mkGroup s = Unary Group s

mkConcat :: Symbol -> Symbol -> Symbol
mkConcat l r = Binary Concat l r

mkAlter :: Symbol -> Symbol -> Symbol
mkAlter l r = Binary Alter l r


-- Token types --
-----------------


data TokenT = GTerm TermT | GNTerm NTermT
  deriving (Eq, Show, Generic, NFData)
--   deriving (Eq, Ord, Show)

data Token = Token {tok :: TokenT, types :: [NTermT], value :: String}
  deriving (Eq, Show, Generic, NFData)
--   deriving (Eq, Ord, Show)


-- AST --
---------

type AST = Tree Token
type Stack = [AST]

-- Helpers --
-------------


-- Compare Token type with a Symbol type. No Symbol existence check is performed
tokCmp :: Token -> Symbol -> Bool
tokCmp (Token (GTerm (TermT t)) _ _)   (Term (TermT s))   = (t == s)
tokCmp (Token (GNTerm (NTermT t)) _ _) (NTerm (NTermT s)) = (t == s)
tokCmp _ _ = False



-- Fold over a symbol, handlers must accept and return a symbolic type
--        Term             NTerm            Unary       Binary          Rule
-- foldS :: (String -> s) -> (String -> s) -> (s -> s) -> (s -> s -> s) -> Symbol -> s
-- foldS t _  _ _ (Term s)     = t s
-- foldS _ nt _ _ (NTerm s)    = nt s
-- foldS _ _  u _ (Optional s) = u s
-- foldS _ _  u _ (Repeat s)   = u s
-- foldS _ _  u _ (Group s)    = u s
-- foldS t nt u b (Concat l r) = b (foldS t nt u b l) (foldS t nt u b r)
-- foldS t nt u b (Alter l r)  = b (foldS t nt u b l) (foldS t nt u b r)


doConcatify :: Symbol -> Symbol
doConcatify (Term (TermT (x:xs))) | xs /= []  = Binary Concat (Term $ TermT [x]) (doConcatify . Term $ TermT xs)
                                  | otherwise = Term $ TermT (x:xs)
doConcatify (Unary op s)          = Unary op (doConcatify s)
doConcatify (Binary op l r)       = Binary op (doConcatify l) (doConcatify r)
doConcatify s                     = s

-- Convert TermS "xyz" into Concat (TermS "x") (Concat (TermS "y") (TermS "z"))
concatify :: RulesDef -> RulesDef
concatify rules = map (\rule -> Define (lhs rule) (doConcatify . rhs $ rule)) rules


-- print_ast :: AST -> IO ()
-- print_ast = putStrLn . drawTree . fmap (show . tok)
print_ast :: AST -> IO ()
print_ast = putStrLn . drawTree . fmap label
  where
    label (Token (GTerm (TermT s)) _ _)   = show s
    label (Token (GNTerm (NTermT s)) _ _) = s
