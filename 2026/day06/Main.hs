module Main where

import Aoc (readInputLines)
import Data.List (find, minimumBy)
import Data.Map (Map)
import Data.Map qualified as Map
import Data.Ord (comparing)
import Data.Set (Set)
import Data.Set qualified as Set

center :: Map Int (Set Int) -> Int
center graph
  | Map.size graph == 1 = fst (Map.findMin graph)
  | otherwise = center peeled
  where
    counts = Map.map remaining graph
    maxConnections = maximum counts
    inner = Map.keysSet (Map.filter (== maxConnections) counts)
    remaining s = Set.size (Set.intersection (Map.keysSet graph) s)
    peeled = Map.restrictKeys graph inner

part1 :: Map Int (Set Int) -> Int
part1 = center

distances :: Map Int (Set Int) -> Int -> Map Int Int
distances graph node = go Map.empty (Set.singleton node) 0
  where
    neighbors n = Map.findWithDefault Set.empty n graph
    go dist frontier d
      | Set.null frontier = dist
      | otherwise = go dist' next (d + 1)
      where
        dist' = Map.union dist (Map.fromSet (const d) frontier)
        next = Set.difference frontierNeighbors lightsAlreadyInDist
          where
            frontierNeighbors = foldMap neighbors frontier
            lightsAlreadyInDist = Map.keysSet dist'

corners :: Map Int (Set Int) -> (Int, Int)
corners graph = (firstCorner, secondCorner)
  where
    cornerConnections = 2
    cornerLights = Map.keys (Map.filter ((== cornerConnections) . Set.size) graph)
    (firstCorner : others) = cornerLights
    secondCorner = minimumBy (comparing (distancesFromFirst Map.!)) others
    distancesFromFirst = distances graph firstCorner

part2 :: Map Int (Set Int) -> (Int, Int)
part2 graph = (fst refC1 + dx, snd refC1 + dy)
  where
    (dx, dy) = findTransform (vector c1 (coordinates 2026))
    refC1 = (47, 30)
    refC2 = (29, 59)
    refC3 = (56, 35)
    refT12 = vector refC1 refC2
    refT13 = vector refC1 refC3
    c1 = coordinates 1
    c2 = coordinates 2
    c3 = coordinates 3
    t12 = vector c1 c2
    t13 = vector c1 c3
    vector (x1, y1) (x2, y2) = (x2 - x1, y2 - y1)
    transforms =
      [ \(x, y) -> (x, y),
        \(x, y) -> (x, -y),
        \(x, y) -> (-x, -y),
        \(x, y) -> (-x, y),
        \(x, y) -> (y, -x),
        \(x, y) -> (-y, -x),
        \(x, y) -> (-y, x),
        \(x, y) -> (y, x)
      ]
    (firstCorner, secondCorner) = corners graph
    fromFirst = distances graph firstCorner -- (x + y)
    fromSecond = distances graph secondCorner -- (n - x) + y
    n = fromFirst Map.! secondCorner -- number of wires along one edge of the grid
    coordinates :: Int -> (Int, Int)
    coordinates light = ((a - b + n) `div` 2, (a + b - n) `div` 2)
      where
        a = fromFirst Map.! light
        b = fromSecond Map.! light
    findTransform = case find vectorMatch transforms of
      Just result -> result
      Nothing -> error "Cannot solve problem"
    vectorMatch transform = transform t12 == refT12 && transform t13 == refT13

parseLine :: String -> [(Int, Int)]
parseLine s = case break (== '-') s of
  (node, '-' : connected) -> [(read node, c) | c <- parseConnected connected]
  _ -> error ("Invalid input: " ++ s)
  where
    parseConnected :: String -> [Int]
    parseConnected cs = map read (words (map (\c -> if c == ',' then ' ' else c) cs))

toAdjacencyMap :: [(Int, Int)] -> Map Int (Set Int)
toAdjacencyMap cs = Map.fromListWith Set.union (concatMap (\(a, b) -> [(a, Set.singleton b), (b, Set.singleton a)]) cs)

main :: IO ()
main = do
  input <- readInputLines 6
  let connections = concatMap parseLine input
  let adjacencyMap = toAdjacencyMap connections
  print (part1 adjacencyMap)
  print (part2 adjacencyMap)
