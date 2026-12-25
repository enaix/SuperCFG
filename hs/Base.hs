-- |Base type definitions

module Base where

newtype TermT = TermT String
  -- We do not implement TermsRange yet
  deriving (Eq, Show)

newtype NTermT = NTermT String
  deriving (Eq, Show)

-- data UnaryOp =
--   deriving (Eq, Show)
--
-- data BinaryOp =
--   deriving (Eq, Show)

-- We implement operands with multiple values implicitly using currying
data Symbol = Term String | NTerm String | Optional Symbol | Repeat Symbol | Group Symbol | Concat Symbol Symbol | Alter Symbol Symbol
  -- Comment, SpecialSeq, Except and End operators are omitted due to redundancy or missing implementation
  deriving (Eq, Show)


-- We define rules and rule definitions separately, so that there is less confusion

data Rule = Define {lhs :: NTermT, rhs :: Symbol}
  deriving (Eq, Show)

type RulesDef = [Rule]

-- This is enough for defining EBNFs!



-- Helpers

-- Fold over a symbol, handlers must accept and return a symbolic type
--        Term             NTerm            Unary       Binary          Rule
foldS :: (String -> s) -> (String -> s) -> (s -> s) -> (s -> s -> s) -> Symbol -> s
foldS t _  _ _ (Term s)     = t s
foldS _ nt _ _ (NTerm s)    = nt s
foldS _ _  u _ (Optional s) = u s
foldS _ _  u _ (Repeat s)   = u s
foldS _ _  u _ (Group s)    = u s
foldS t nt u b (Concat l r) = b (foldS t nt u b l) (foldS t nt u b r)
foldS t nt u b (Alter l r)  = b (foldS t nt u b l) (foldS t nt u b r)


-- isUnaryOp :: Symbol -> Bool
-- isUnaryOp (Optional _) = True
-- isUnaryOp (Repeat _)   = True
-- isUnaryOp (Group _)    = True
-- isUnaryOp _          = False
--
-- isBinaryOp :: Symbol -> Bool
-- isBinaryOp (Concat _) = True
-- isBinaryOp (Alter _)  = True
-- isBinaryOp _        = False

isOpType :: Symbol -> Bool
isOpType NTermType = False
isOpType TermType  = False
isOpType _         = True


-- Get nterm rules by nterm name
getRuleDef :: EBNF -> NTermType -> Symbol
getRuleDef (RulesDef ((Define (x, rules)), next)) nt | x == nt   = rules
                                                     | otherwise = getRuleDef next nt
getRuleDef End _ = undefined  -- if the rule does not exist
