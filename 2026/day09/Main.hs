module Main where

import Aoc (readInputLines)
import Data.Map (Map)
import Data.Map qualified as Map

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

data RelativePosition
  = T -- Top
  | L -- Left
  | R -- Right
  | B -- Bottom
  deriving (Show, Eq, Enum, Bounded)

allRelativePositions :: [RelativePosition]
allRelativePositions = [minBound .. maxBound]

data Connectivity
  = Must
  | May
  | MustNot
  deriving (Show, Eq)

connections :: Shape -> [RelativePosition]
connections shape = case shape of
  Vertical -> [T, B]
  Horizontal -> [L, R]
  TL -> [B, R]
  TR -> [B, L]
  BL -> [T, R]
  BR -> [T, L]

opposite :: RelativePosition -> RelativePosition
opposite relativePosition = case relativePosition of
  T -> B
  B -> T
  L -> R
  R -> L

checkConnectivity :: RelativePosition -> Maybe Tile -> Connectivity
checkConnectivity relativePosition maybeTile = case maybeTile of
  Nothing -> MustNot
  Just Obstruction -> MustNot
  Just Damaged -> May
  Just (Trace shape)
    | opposite relativePosition `elem` connections shape -> Must
    | otherwise -> MustNot

candidates :: Map (Int, Int) Tile -> (Int, Int) -> [Shape]
candidates grid coord = filter compatibleShape allShapes
  where
    neighbors :: [(RelativePosition, Maybe Tile)]
    neighbors = map (\rp -> (rp, Map.lookup (relativePosition rp coord) grid)) allRelativePositions
    neighborsConnectivity :: [(RelativePosition, Connectivity)]
    neighborsConnectivity = map (\(rp, maybeTile) -> (rp, checkConnectivity rp maybeTile)) neighbors
    relativePosition rp (i, j) = case rp of
      T -> (i, j - 1)
      B -> (i, j + 1)
      L -> (i - 1, j)
      R -> (i + 1, j)
    compatibleShape shape = all agrees neighborsConnectivity
      where
        agrees (rp, connectivity) = case connectivity of
          Must -> rp `elem` connections shape
          MustNot -> not (rp `elem` connections shape)
          May -> True

deduct :: Map (Int, Int) Tile -> Map (Int, Int) Tile
deduct grid
  | next == grid = grid
  | otherwise = deduct next
  where
    next = Map.mapWithKey applyContraints grid
    applyContraints coord tile
      | tile == Damaged, [shape] <- cs = Trace shape
      | otherwise = tile
      where
        cs = candidates grid coord

score :: Map (Int, Int) Tile -> Int
score grid = sum (map (\(pf, s) -> pf * s) scores)
  where
    scores = map (\(coord, tile) -> (positionFactor coord, scoreTile tile)) (Map.toList grid)
    scoreTile (Trace shape) = case shape of
      Vertical -> 2
      Horizontal -> 3
      TL -> 5
      TR -> 7
      BL -> 11
      BR -> 13
    scoreTile t = 0
    positionFactor (i, j) = 1 + i * 1000 + j

part1 :: Map (Int, Int) Tile -> Int
part1 = score . deduct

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

parseGrid :: [String] -> Map (Int, Int) Tile
parseGrid ss = Map.fromList (concatMap (\(j, s) -> parseRow s j) (indexed ss))
  where
    parseRow :: String -> Int -> [((Int, Int), Tile)]
    parseRow s j = map (\(i, c) -> ((i, j), parseTile c)) (indexed s)

main :: IO ()
main = do
  input <- readInputLines 9
  let grid = parseGrid input
  print (part1 grid)
