module Main where

import Aoc (readInputLines)
import Data.Set (Set)
import Data.Set qualified as Set

part1 :: Int -> Int -> Set (Int, Int) -> Int
part1 width height trees =
  length
    [ ()
    | (x, y) <- Set.toList trees,
      i <- [1 .. min (width - y - 1) (height - x - 1)],
      isSquare (x, y) i
    ]
  where
    -- turn Set.member into an infix operator with backticks, and the section (`Set.member` trees)
    -- fills in the right-hand operand. The argument order stays the same as Set.member p trees
    isSquare (x, y) i = all (`Set.member` trees) [(x, y + i), (x + i, y), (x + i, y + i)]

part2 :: Int -> Int -> Set (Int, Int) -> Int
part2 width height trees =
  length
    [ ()
    | (x, y) <- Set.toList trees,
      l <- [1 .. height - 1 - x],
      k <- [0 .. l - 1], -- 0 covers the flat squares
      let (a, b) = (k, l - k),
      all
        (`Set.member` trees)
        [ (x, y),
          (x + a, y + b),
          (x + a + b, y + b - a),
          (x + b, y - a)
        ]
    ]

-- xs are rows, and ys are cols!
parse :: [String] -> Set (Int, Int)
parse ls = Set.fromList [(i, j) | (i, cs) <- withIndex ls, (j, c) <- withIndex cs, c == '#']
  where
    withIndex :: [a] -> [(Int, a)]
    withIndex = zip [0 ..]

main :: IO ()
main = do
  ls <- readInputLines 3
  let height = length ls
      width = case ls of
        (firstLine : _) -> length firstLine
        [] -> 0
      trees = parse ls
  print (part1 width height trees)
  print (part2 width height trees)
