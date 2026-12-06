module Main where

import Aoc (readInputLines)
import Data.Set (Set)
import Data.Set qualified as Set

type Tilts = Int -> [Int]

countSquares :: Tilts -> Int -> Set (Int, Int) -> Int
countSquares tiltsFor height trees =
  length
    [ ()
    | (r, c) <- Set.toList trees,
      size <- [1 .. height - 1 - r],
      tilt <- tiltsFor size,
      let (dr, dc) = (tilt, size - tilt),
      all
        (`Set.member` trees)
        [ (r, c),
          (r + dr, c + dc),
          (r + dr + dc, c + dc - dr),
          (r + dc, c - dr)
        ]
    ]

part1 :: Int -> Set (Int, Int) -> Int
part1 = countSquares gridAligned
  where
    gridAligned = const [0]

part2 :: Int -> Set (Int, Int) -> Int
part2 = countSquares anyRotation
  where
    anyRotation size = [0 .. size - 1]

parse :: [String] -> Set (Int, Int)
parse rows = Set.fromList [(r, c) | (r, row) <- indexed rows, (c, '#') <- indexed row]
  where
    indexed :: [a] -> [(Int, a)]
    indexed = zip [0 ..]

main :: IO ()
main = do
  rows <- readInputLines 3
  let height = length rows
      trees = parse rows
  print (part1 height trees)
  print (part2 height trees)
