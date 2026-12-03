module Aoc (readInput, readInputLines, readInputInts) where

import System.Environment (getArgs)
import Text.Printf (printf)

-- | Reads day N's input: the file given as first argument if any
-- (e.g. an example), otherwise dayNN/input.txt.
readInput :: Int -> IO String
readInput day = do
  args <- getArgs
  readFile $ case args of
    path : _ -> path
    [] -> printf "day%02d/input.txt" day

-- | Same as 'readInput', split into lines.
readInputLines :: Int -> IO [String]
readInputLines day = lines <$> readInput day

-- | Same as 'readInputLines', with one Int per line.
readInputInts :: Int -> IO [Int]
readInputInts day = map read <$> readInputLines day
