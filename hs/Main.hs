-- Only needed for NFData for accurate execution time calculation. (Base.hs): Comment out NFData derivations and uncomment the ones below to disable
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}

module Main where

import Base
import Preprocess
import Parser

import System.IO (hFlush, stdout, isEOF)
import GHC.Clock (getMonotonicTimeNSec)
import Control.Exception (evaluate)
import Control.Monad (unless)
import Text.Printf (printf)
import Control.DeepSeq (force)



-- Original file: examples/calc.cpp
digit  = mkNTerm "digit"
number = mkNTerm "number"

add    = mkNTerm "add"
sub    = mkNTerm "sub"
mul    = mkNTerm "mul"
fdiv   = mkNTerm "div"
op     = mkNTerm "op"

ari    = mkNTerm "ari"  -- arithmetic
group  = mkNTerm "group"

digits = [
  Define (NTermT "digit") $ mkRepeat $ mkAlter (mkTerm "1") $ mkAlter (mkTerm "2") $ mkAlter (mkTerm "3") $ mkAlter (mkTerm "4") $
    mkAlter (mkTerm "5") $ mkAlter (mkTerm "6") $ mkAlter (mkTerm "7") $ mkAlter (mkTerm "8") (mkTerm "9"),

  Define (NTermT "number") $ mkRepeat digit,

  Define (NTermT "add") $ mkConcat op $ mkConcat (mkTerm "+") op,
  Define (NTermT "sub") $ mkConcat op $ mkConcat (mkTerm "-") op,
  Define (NTermT "mul") $ mkConcat op $ mkConcat (mkTerm "*") op,
  Define (NTermT "div") $ mkConcat op $ mkConcat (mkTerm "/") op,

  Define (NTermT "group") $ mkConcat (mkTerm "(") $ mkConcat op (mkTerm ")"),
  Define (NTermT "ari") $ mkAlter add $ mkAlter sub $ mkAlter mul fdiv,
  Define (NTermT "op") $ mkAlter number $ mkAlter ari group
  ]



main :: IO ()
main = loop
  where
    tm = termTypesMap digits
    root = NTermT "op"

    loop = do
      putStr "calc> "
      hFlush stdout

      eof <- isEOF
      unless eof $ do
        input <- getLine

        unless (input == ":q") $ do
          case tokenize tm input of
            Nothing -> putStrLn "Tokenization error"

            Just tokens -> do
              start <- getMonotonicTimeNSec

              -- ast <- evaluate $ run_parser digits root tokens
              ast <- evaluate $ force $ run_parser digits root tokens  -- NFData

              end <- getMonotonicTimeNSec

              maybe (putStrLn "Syntax error") print_ast ast

              printf "Parsing time: %.3f ms\n"
                (fromIntegral (end - start) / 1e6 :: Double)

          loop
