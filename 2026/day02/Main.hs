module Main where

import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map

import Aoc (readInput)

data Waypoint = Red | Orange | Yellow | Green | Blue | Violet
  deriving (Show, Eq, Ord, Enum, Bounded)

prev :: (Eq a, Enum a, Bounded a) => a -> a
prev w 
  | w == minBound = maxBound
  | otherwise = pred w

next :: (Eq a, Enum a, Bounded a) => a -> a
next w
  | w == maxBound = minBound
  | otherwise = succ w

distance :: Waypoint -> Waypoint -> Int
distance src dst = go (next src) dst 1
  where
    go :: Waypoint -> Waypoint -> Int -> Int
    go w1 w2 acc
      | w1 == w2 = acc
      | otherwise = go (next w1) w2 (acc + 1)

frequencies :: [Waypoint] -> Map Waypoint Int
frequencies ws = Map.fromListWith (+) [(w, 1) | w <- ws]

part1 :: [Waypoint] -> Int
part1 = foldl' step 0 . pair
  where
    pair :: [Waypoint] -> [(Waypoint, Waypoint)]
    pair xs = zip xs (drop 1 xs)
    step acc (w1, w2) = acc + distance w1 w2

part2 :: [Waypoint] -> Int
part2 [] = 0
part2 (startPoint : waypoints)  = go startPoint startPoint (frequencies waypoints) 0
  where
    go :: Waypoint -> Waypoint -> Map Waypoint Int -> Int -> Int
    go pos candidate freq dist
      | Map.null freq = dist
      | Map.member candidate freq = dist + go candidate candidate updatedFreq (distance pos candidate)
      | otherwise = go pos (prev candidate) freq dist
      where
        updatedFreq = removeOne candidate freq
    removeOne = Map.update (\n -> if n > 1 then Just (n - 1) else Nothing)

parse :: String -> Either String [Waypoint]
parse = traverse toWaypoint . sanitize
  where
    sanitize = filter (/= '\n')
    toWaypoint :: Char -> Either String Waypoint
    toWaypoint c = case c of
      'r' -> Right Red
      'o' -> Right Orange
      'y' -> Right Yellow
      'g' -> Right Green
      'b' -> Right Blue
      'v' -> Right Violet
      _ -> Left ("Invalid waypoint: " ++ show c)

main :: IO ()
main = do
  let startPoint = Red
  input <- readInput 2
  case parse input of
    Left err -> fail err
    Right waypoints -> do 
      let path = startPoint : waypoints  
      print (part1 path)
      print (part2 path)
