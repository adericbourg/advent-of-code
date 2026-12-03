module Main where

import Aoc (readInputInts)
import Data.List (sortOn)
import Data.Map (Map)
import Data.Map.Strict qualified as Map
import Data.Ord (Down (Down))

boundUsedInts :: (Ord b) => ((Int, Int) -> b) -> [Int] -> [Int]
--               ───┬───   ────────┬────────     ──┬──    ──┬──
--                  │              │               │        └ returns: the chosen ints
--                  │              │               └ 2nd arg: the input
--                  │              └ 1st arg: a function from a (number, count) pair to some b
--                  └ "b can be any type, as long as it can be sorted"
boundUsedInts order ids = map fst (take topN (sorted (Map.toList (count ids))))
  where
    topN = 3
    count :: [Int] -> Map Int Int
    count xs = Map.fromListWith (+) [(x, 1) | x <- xs]
    sorted :: [(Int, Int)] -> [(Int, Int)]
    sorted = sortOn order

mostUsedInts :: [Int] -> [Int]
mostUsedInts = boundUsedInts (Down . snd)

leastUsedInts :: [Int] -> [Int]
leastUsedInts = boundUsedInts snd

part1 :: [Int] -> Int
part1 input = product (mostUsedInts input)

part2 :: [Int] -> Int
part2 input = product (leastUsedInts input)

main :: IO ()
main = do
  input <- readInputInts 1
  print (part1 input)
  print (part2 input)
