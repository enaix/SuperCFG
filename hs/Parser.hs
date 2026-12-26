-- | Parser loop

module Parser where

import Base
import Preprocess

import Data.List


-- We can do it faster by switching to sets
typeUnion :: [Token] -> [NTermT]
typeUnion stack = foldl' (\l r -> intersect l (types r)) (types $ stack !! 0) stack

-- TODO implement descend

-- reduce :: [Token] -> ([Token], Bool)
-- reduce stack =
