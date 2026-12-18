module Main where

import Aoc (readInputLines)
import Data.Map (Map)
import Data.Map qualified as Map

data Location
  = Coordinates (Int, Int)
  | Between String String
  | VectorFrom String (Int, Int)
  deriving (Show, Eq)

resolve :: Map String Location -> String -> (Int, Int)
resolve locations artifact = case locations Map.! artifact of
  Coordinates c -> c
  Between a b -> middleOf (resolve locations a) (resolve locations b)
  VectorFrom x v -> translate (resolve locations x) v
  where
    middleOf (x1, y1) (x2, y2) = ((x1 + x2) `div` 2, (y1 + y2) `div` 2)
    translate (x, y) (dx, dy) = (x + dx, y + dy)

part1 :: Map String Location -> (Int, Int)
part1 locations = resolve locations "SHOVEL"

parseLine :: String -> (String, Location)
parseLine s = case words s of
  [o, "is", "at", coord] -> (o, Coordinates (parsePair coord))
  [o, "is", "between", a, "and", b] -> (o, Between a b)
  [o, "is", v, "from", o'] -> (o, VectorFrom o' (parsePair v))
  _ -> error ("Unknown input: " ++ s)
  where
    parsePair p = case words (map (\c -> if c `elem` ",+" then ' ' else c) p) of
      [x, y] -> (read x, read y)
      _ -> error ("Invalid pair format: " ++ p)

main :: IO ()
main = do
  input <- readInputLines 7
  let locations = Map.fromList (map parseLine input)
  print (part1 locations)
