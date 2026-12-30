module Main where

import Aoc (readInputLines)
import Data.List (delete)
import Data.Map (Map)
import Data.Map qualified as Map

type Position = (Int, Int) -- (col, row)

type Grid = Map Position Tile

data Tile
  = Trace Shape
  | Obstruction
  | Damaged
  deriving (Show, Eq)

data Shape
  = Vertical
  | Horizontal
  | TL -- F
  | TR -- 7
  | BL -- L
  | BR -- J
  deriving (Show, Eq, Enum, Bounded)

allShapes :: [Shape]
allShapes = [minBound .. maxBound]

data Direction
  = T -- Top
  | L -- Left
  | R -- Right
  | B -- Bottom
  deriving (Show, Eq, Enum, Bounded)

allDirections :: [Direction]
allDirections = [minBound .. maxBound]

data Connectivity
  = Must
  | May
  | MustNot
  deriving (Show, Eq)

connections :: Shape -> [Direction]
connections shape = case shape of
  Vertical -> [T, B]
  Horizontal -> [L, R]
  TL -> [B, R]
  TR -> [B, L]
  BL -> [T, R]
  BR -> [T, L]

opposite :: Direction -> Direction
opposite direction = case direction of
  T -> B
  B -> T
  L -> R
  R -> L

printTime :: Tile -> Int
printTime (Trace shape) = case shape of
  Vertical -> 2
  Horizontal -> 3
  TL -> 5
  TR -> 7
  BL -> 11
  BR -> 13
printTime _ = 0

checkConnectivity :: Direction -> Maybe Tile -> Connectivity
checkConnectivity direction maybeTile = case maybeTile of
  Nothing -> MustNot
  Just Obstruction -> MustNot
  Just Damaged -> May
  Just (Trace shape)
    | opposite direction `elem` connections shape -> Must
    | otherwise -> MustNot

neighborPosition :: Direction -> Position -> Position
neighborPosition d (col, row) = case d of
  T -> (col, row - 1)
  B -> (col, row + 1)
  L -> (col - 1, row)
  R -> (col + 1, row)

candidates :: Grid -> Position -> [Shape]
candidates grid coord = filter compatibleShape allShapes
  where
    neighborsConnectivity :: [(Direction, Connectivity)]
    neighborsConnectivity =
      [ (d, checkConnectivity d (Map.lookup (neighborPosition d coord) grid))
      | d <- allDirections
      ]
    compatibleShape shape = all agrees neighborsConnectivity
      where
        agrees (d, connectivity) = case connectivity of
          Must -> d `elem` connections shape
          MustNot -> d `notElem` connections shape
          May -> True

deduct :: Grid -> Grid
deduct grid
  | next == grid = grid
  | otherwise = deduct next
  where
    next = Map.mapWithKey applyConstraints grid
    applyConstraints coord tile
      | tile == Damaged, [shape] <- cs = Trace shape
      | otherwise = tile
      where
        cs = candidates grid coord

score :: Grid -> Int
score grid = sum scores
  where
    scores = [positionFactor coord * printTime tile | (coord, tile) <- Map.toList grid]
    positionFactor (col, row) = 1 + col * 1000 + row

part1 :: Grid -> Int
part1 = score . deduct

traceEnd :: Grid -> Position -> Direction -> Position
traceEnd grid position direction = case Map.lookup next grid of
  Just Damaged -> next
  Just (Trace shape)
    | [exit] <- delete (opposite direction) (connections shape) -> traceEnd grid next exit
  _ -> error "Invalid path"
  where
    next = neighborPosition direction position

closesLoop :: Grid -> Position -> Shape -> Bool
closesLoop grid coord shape = case connections shape of
  [d1, d2] -> joins d1 d2 || joins d2 d1
  _ -> False
  where
    joins from to = traceEnd grid coord from == neighborPosition to coord

close :: Grid -> Grid
close grid
  | next == grid = grid
  | otherwise = close next
  where
    next = Map.mapWithKey applyConstraints grid
    applyConstraints coord tile
      | tile == Damaged, [shape] <- cs = Trace shape
      | otherwise = tile
      where
        cs = filter (not . closesLoop grid coord) (candidates grid coord)

part2 :: Grid -> Int
part2 = score . close . deduct

indexed :: [a] -> [(Int, a)]
indexed = zip [0 ..]

parseTile :: Char -> Tile
parseTile c = case c of
  '.' -> Damaged
  '#' -> Obstruction
  _ -> Trace parseShape
  where
    parseShape :: Shape
    parseShape = case c of
      'F' -> TL
      '7' -> TR
      'L' -> BL
      'J' -> BR
      '|' -> Vertical
      '-' -> Horizontal
      _ -> error ("Invalid tile: " ++ [c])

parseGrid :: [String] -> Grid
parseGrid ss = Map.fromList [((col, row), parseTile c) | (row, s) <- indexed ss, (col, c) <- indexed s]

main :: IO ()
main = do
  input <- readInputLines 9
  let grid = parseGrid input
  print (part1 grid)
  print (part2 grid)
