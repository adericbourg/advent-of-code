module Main where

import Aoc (readInput)

data Waypoint = Red | Orange | Yellow | Green | Blue | Violet
  deriving (Show, Eq, Enum, Bounded)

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

part1 :: [Waypoint] -> Int
part1 = foldl' step 0 . pair
  where
    pair :: [Waypoint] -> [(Waypoint, Waypoint)]
    pair xs = zip xs (drop 1 xs)
    step acc (w1, w2) = acc + distance w1 w2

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
      _ -> Left ("Invalid waypoint: " ++ [c])

main :: IO ()
main = do
  let startPoint = Red
  input <- readInput 2
  case parse input of
    Left err -> fail err
    Right waypoints -> do 
      let path = startPoint : waypoints  
      print (part1 path)
