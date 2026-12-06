module Main where

import Aoc (readInputLines)
import Data.Set (Set)
import Data.Set qualified as Set

part1 :: Int -> Int -> Set (Int, Int) -> Int
part1 width height trees = foldl' step 0 trees
  where
    step :: Int -> (Int, Int) -> Int
    step acc (x, y) = acc + length [i | i <- [1 .. min (width - x) (height - y)], isSquare (x, y) i]
    isSquare :: (Int, Int) -> Int -> Bool
    -- backticks flip the arguments of Set.member
    isSquare (x, y) i = all (`Set.member` trees) [(x, y + i), (x + i, y), (x + i, y + i)]

parse :: [String] -> Set (Int, Int)
parse ls = Set.fromList (concatMap parseLine (withIndex ls))
  where
    withIndex :: [a] -> [(Int, a)]
    withIndex = zip [0 ..]
    parseLine :: (Int, [Char]) -> [(Int, Int)]
    parseLine (i, cs) = map (\(j, c) -> (i, j)) (filter (\(_, c) -> c == '#') (withIndex cs))

main :: IO ()
main = do
  ls <- readInputLines 3
  let height = length ls
      width = case ls of
        (firstLine : _) -> length firstLine
        [] -> 0
      trees = parse ls
  print (part1 width height trees)
