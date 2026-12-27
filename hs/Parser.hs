-- | Parser loop. Check cfg/parser.h

module Parser where

import Base
import Preprocess

import Data.List
import Data.Map (findWithDefault)
import Data.Tree (Tree(..))
import Data.Maybe (listToMaybe, fromMaybe)


-- We can do it faster by switching to sets
typeUnion :: [Token] -> [NTermT]
typeUnion stack = foldl' (\l r -> intersect l (types r)) (types $ stack !! 0) stack



-- Original implementation: cfg/parser.h : descend_batch_runtime
-- Try to match the stack with the grammar
descend :: [Token] -> Int -> Symbol -> (Bool, Int)
descend x i (Binary Concat l r) | (True, j) <- descend x i l,
                                  (True, k) <- descend x j r = (True, k)
                                | otherwise                  = (False, i)

descend x i (Binary Alter l r) | (True, j) <- descend x i l = (True, j)
                               | otherwise                  = descend x i r

descend x i (Unary Optional s) | (True, j) <- descend x i s = (True, j)
                               | otherwise                  = (True, i)

descend x i (Unary Repeat s) = go i where
    go j
      | (True, k) <- descend x j s,
        k > j                      = go k
      | otherwise                  = (True, j)

descend x i (Unary Group s) = descend x i s

descend x i s | t:_ <- drop i x,
                tokCmp t s = (True, i + 1)
              | otherwise  = (False, i)

-- descend x i (Unary Repeat s) = case descend x i s of
--                                  -- ideally we would like to avoid recursion here
--                                  (True, j) | j > i -> descend x j (Unary Repeat s)
--                                  _                 -> (True, i)
-- descend x i (Term (TermT s))   | (tokCmp (x !! 0) (Term (TermT s)))   = (True, i + 1)
--                                | otherwise                            = (False, i)
-- descend x i (NTerm (NTermT s)) | (tokCmp (x !! 0) (NTerm (NTermT s))) = (True, i + 1)
--                                | otherwise                            = (False, i)



-- Original implementation of the functions below: cfg/parser.h : reduce_runtime



build_node :: RulesDef -> NTermT -> [AST] -> AST
build_node def nt xs = Node token xs
  where
    token = Token (GNTerm nt) nts val
    nts = findWithDefault [] nt (ntermTypesMap def)
    val = concatMap (value . rootLabel) xs

-- Try to apply a reduce operation to a slice of the stack
do_reduce :: RulesDef -> [Token] -> Maybe NTermT
do_reduce _ [] = Nothing
do_reduce def x = find matches (typeUnion x) where
  matches nt = descend x 0 (nterm2def def nt) == (True, length x)
-- Older implementation:
-- do_reduce :: RulesDef -> [Token] -> Maybe NTermT
--                     obtain first matching tu      check if the stack is fully consumed                 find type union & get its def
-- do_reduce def x = fmap fst . find snd . zip tu $ map ((uncurry $ \ok i -> ok && i == length x) . (descend x 0)) (map (nterm2def def) tu) where
--  tu = typeUnion x


-- reduce operation
reduce :: RulesDef -> Stack -> (Stack, Bool)
reduce def x = fromMaybe (x, False) . listToMaybe $ [
    (prefix ++ [build_node def nt suffix], True) | (prefix, suffix) <- zip (inits x) (tails x),
    Just nt <- [do_reduce def (map rootLabel suffix)]
  ]
-- reduce def x = map (do_reduce def) $ tails x


-- Original implementation: cfg/parser.h : reduce_lookahead_runtime
reduce_lookahead :: RulesDef -> Maybe Token -> Stack -> (Stack, Bool)
reduce_lookahead _ (Just lah) stack | x:_ <- reverse stack,
                                      types (rootLabel x) == types lah = (stack, False)

reduce_lookahead def _ stack = reduce def stack


-- Original implementation: cfg/parser.h : SRParser::run()
run_parser :: RulesDef -> NTermT -> [Token] -> Maybe AST
run_parser _ _ [] = Nothing
run_parser def root (x:xs) = go [Node x []] xs
  where
    -- reduce
    go stack input | (r, True) <- reduce_lookahead def (listToMaybe input) stack = go r input

    -- shift
    go stack (t:ts) = go (stack ++ [Node t []]) ts

    -- accept
    go [ast] [] | tok (rootLabel ast) == GNTerm root = Just ast

    -- reject
    go _ [] = Nothing
