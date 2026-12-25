module Main where

import Base
import Preprocess



ebnf = [
  Define (NTermT "Foo") ((Binary Concat (Term $ TermT "abc") (Term $ TermT "xyz"))),
  Define (NTermT "Bar") (Binary Alter (Term $ TermT "abc") (Term $ TermT "123"))
  ]

main :: IO ()
main = do
  putStrLn . show $ nterm2def ebnf (NTermT "Foo")
