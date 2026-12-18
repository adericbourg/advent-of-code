module Main where

import Aoc (readInputLines)
import Data.List (partition)
import Data.Map (Map)
import Data.Map qualified as Map
import Data.Set qualified as Set

data Location
  = Coordinates (Integer, Integer)
  | Between String String
  | VectorFrom String (Integer, Integer)
  deriving (Show, Eq)

data Equation = Equation (Map String Integer) (Integer, Integer)
  deriving (Show, Eq)

resolve :: Map String Location -> String -> (Integer, Integer)
resolve locations artifact = case locations Map.! artifact of
  Coordinates c -> c
  Between a b -> middleOf (resolve locations a) (resolve locations b)
  VectorFrom x v -> translate (resolve locations x) v
  where
    middleOf (x1, y1) (x2, y2) = ((x1 + x2) `div` 2, (y1 + y2) `div` 2)
    translate (x, y) (dx, dy) = (x + dx, y + dy)

part1 :: Map String Location -> (Integer, Integer)
part1 locations = resolve locations "SHOVEL"

part2 :: [Equation] -> (Integer, Integer)
part2 eqs = case reduction of
  [Equation names (x, y)] ->
    let coefficient = names Map.! target
     in (x `div` coefficient, y `div` coefficient)
  _ -> error "Cannot solve for X"
  where
    target = "X"
    allNamesBut x = Set.delete x (Set.unions [Map.keysSet ns | Equation ns _ <- eqs])
    reduction = foldr removeName eqs (allNamesBut target)

removeName :: String -> [Equation] -> [Equation]
removeName name eqs = case partition hasName eqs of
  (pivot : others, rest) -> map (eliminate name pivot) others ++ rest
  ([], rest) -> rest
  where
    hasName (Equation names _) = Map.member name names

scale :: Integer -> Equation -> Equation
scale k (Equation names (x, y)) = Equation (Map.map (* k) names) (k * x, k * y)

add :: Equation -> Equation -> Equation
add (Equation names (x, y)) (Equation names' (x', y')) = Equation (Map.filter (/= 0) (Map.unionWith (+) names names')) (x + x', y + y')

eliminate :: String -> Equation -> Equation -> Equation
eliminate name eq@(Equation names _) eq'@(Equation names' _) = add (scale p eq) (scale (-q) eq')
  where
    p = names' Map.! name
    q = names Map.! name

toEquation :: (String, Location) -> Equation
toEquation (l, Coordinates c) = Equation (Map.fromList [(l, 1)]) c
toEquation (l, Between a b) = Equation (Map.fromList [(l, 2), (a, -1), (b, -1)]) (0, 0)
toEquation (l, VectorFrom a v) = Equation (Map.fromList [(l, 1), (a, -1)]) v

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
  let locations = map parseLine input
  let locationMap = Map.fromList locations
  let equations = map toEquation locations
  print (part1 locationMap)
  print (part2 equations)
