module Main where

import Aoc (readInputLines)
import Data.Set (Set)
import Data.Set qualified as Set

type Offsets = Int -> [Int]

countSquares :: Offsets -> Int -> Set (Int, Int) -> Int
countSquares offsetsFor height trees =
  length
    [ ()
    | (x, y) <- Set.toList trees, -- xs are rows, and ys are cols!
      l <- [1 .. height - 1 - x],
      k <- offsetsFor l,
      let (a, b) = (k, l - k),
      all
        (`Set.member` trees)
        [ (x, y),
          (x + a, y + b),
          (x + a + b, y + b - a),
          (x + b, y - a)
        ]
    ]

part1 :: Int -> Set (Int, Int) -> Int
part1 = countSquares (const [0])

part2 :: Int -> Set (Int, Int) -> Int
part2 = countSquares (\l -> [0 .. l - 1])

parse :: [String] -> Set (Int, Int)
parse ls = Set.fromList [(i, j) | (i, cs) <- withIndex ls, (j, c) <- withIndex cs, c == '#']
  where
    withIndex :: [a] -> [(Int, a)]
    withIndex = zip [0 ..]

main :: IO ()
main = do
  ls <- readInputLines 3
  let height = length ls
      trees = parse ls
  print (part1 height trees)
  print (part2 height trees)
