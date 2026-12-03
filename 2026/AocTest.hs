-- Tests for Aoc. Run from 2026/: stack runghc AocTest.hs
module Main where

import Aoc (readInput, readInputInts, readInputLines)
import Control.Exception (finally)
import Control.Monad (unless)
import System.Directory (createDirectory, getTemporaryDirectory, removeDirectoryRecursive, withCurrentDirectory)
import System.Environment (withArgs)

check :: (Eq a, Show a) => String -> a -> a -> IO ()
check name want got = do
  unless (want == got) $ error (name ++ ": expected " ++ show want ++ ", got " ++ show got)
  putStrLn ("ok  " ++ name)

main :: IO ()
main = do
  tmp <- (++ "/aoc-test") <$> getTemporaryDirectory
  createDirectory tmp
  flip finally (removeDirectoryRecursive tmp) $ withCurrentDirectory tmp $ do
    createDirectory "day99"
    writeFile "day99/input.txt" "a\nb\n"
    createDirectory "day01"
    writeFile "day01/input.txt" "one\n"
    writeFile "example.txt" "x\n\ny\n"
    writeFile "ints.txt" "199\n-200\n0\n"

    withArgs [] $ do
      readInput 99 >>= check "default path is dayNN/input.txt" "a\nb\n"
      readInput 1 >>= check "single-digit day is zero-padded" "one\n"
      readInputLines 99 >>= check "no empty item for the trailing newline" ["a", "b"]

    withArgs ["example.txt"] $ do
      readInput 99 >>= check "argument overrides the default path" "x\n\ny\n"
      readInputLines 99 >>= check "blank lines are kept as empty items" ["x", "", "y"]

    withArgs ["ints.txt"] $
      readInputInts 99 >>= check "one Int per line, negatives included" [199, -200, 0]
