-- | Parser loop

module Parser where

import Base
import Preprocess

import Data.List


-- We can do it faster by switching to sets
typeUnion :: [Token] -> [NTermT]
typeUnion stack = foldl' (\l r -> intersect l (types r)) (types $ stack !! 0) stack



-- Try to match the stack with the grammar
descend :: [Token] -> Int -> Symbol -> (Bool, Int)
descend x i (Term (TermT s))   | (tokCmp (x !! 0) (Term (TermT s)))   = (True, i + 1)
                               | otherwise                            = (False, i)
descend x i (NTerm (NTermT s)) | (tokCmp (x !! 0) (NTerm (NTermT s))) = (True, i + 1)
                               | otherwise                            = (False, i)

descend x i (Binary Concat l r) | (True, j) <- descend x i l,
                                  (True, k) <- descend x j r = (True, k)
                                | otherwise                  = (False, i)

descend x i (Binary Alter l r) | (True, j) <- descend x i l = (True, j)
                               | otherwise                  = descend x i r

descend x i (Unary Optional s) | (True, j) <- descend x i s = (True, j)
                               | otherwise                  = (True, i)

descend x i (Unary Repeat s) = case descend x i s of
                                 -- ideally we would like to avoid recursion here
                                 (True, j) | j > i -> descend x j (Unary Repeat s)
                                 _                 -> (True, i)
descend x i (Unary Group s) = descend x i s


-- TODO implement build_ast

-- Try to apply a reduce operation to a slice of the stack
do_reduce :: RulesDef -> [Token] -> Maybe NTermT
--                  obtain first matching tu      check if the stack is fully consumed                 find type union & get its def
do_reduce def x = fmap fst . find snd . zip tu $ map ((uncurry $ \ok i -> ok && i == length x) . (descend x 0)) (map (nterm2def def) tu) where
  tu = typeUnion x

-- reduce :: RulesDef -> [Token] -> ([Token], Bool)
-- reduce def x = map (do_reduce def) $ tails x  -- do something here

-- TODO don't forget to check if the next symbol is of the same type! (then we add it to the stack)
