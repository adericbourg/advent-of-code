module Main where

import Aoc (readInputLines)
import Data.Map (Map)
import Data.Map qualified as Map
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
