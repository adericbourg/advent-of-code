module Main where

import Aoc (readInputInts)
import Data.List (sortOn)
import Data.Map (Map)
import Data.Map.Strict qualified as Map
import Data.Ord (Down (..))

frequencies :: [Int] -> Map Int Int
frequencies xs = Map.fromListWith (+) [(x, 1) | x <- xs]

top3By :: (Ord b) => (Int -> b) -> [Int] -> [Int]
--        ───┬───   ─────┬─────
--           │           │
--           │           │ 
--           │           └ 1st arg: a function from a (number, count) pair to some b
--           └ "b can be any type, as long as it can be sorted"
top3By key = map fst . take 3 . sortOn (key . snd) . Map.toList . frequencies

part1 :: [Int] -> Int
part1 = product . top3By Down

part2 :: [Int] -> Int
part2 = product . top3By id

main :: IO ()
main = do
  input <- readInputInts 1
  print (part1 input)
  print (part2 input)
