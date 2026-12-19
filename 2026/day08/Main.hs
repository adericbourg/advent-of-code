module Main where

import Aoc (readInputLines)
import Data.List (stripPrefix)

step :: Int -> String -> String
step n s = s ++ (reverse . take n . drop (n - 1)) s

generate :: String -> Int -> String
generate s minLen = go 1 s
  where
    go n acc
      | length acc >= minLen = acc
      | otherwise = go (n + 1) (step n acc)

stepAt :: Int -> Int -> Int
stepAt k p = ceiling ((sqrt (fromIntegral (8 * (p - k) + 1)) - 1) / 2 :: Double)

sourceOf :: Int -> Int -> Int -> Int
sourceOf k n p = l + 2 * n - p
  where
    l = k + n * (n - 1) `div` 2

part1 :: String -> Int -> Int -> String
part1 seed start len = (take len . drop (start - 1) . generate seed) (start + len)

part2 :: String -> Int -> Int -> String
part2 seed start len = map charAt [start .. start + len - 1]
  where
    k = length seed
    charAt p
      | p <= k = seed !! (p - 1)
      | otherwise = charAt (sourceOf k (stepAt k p) p)

parseSeed :: String -> String
parseSeed s = case words s of
  ["Seed:", seed] -> seed
  _ -> error ("Invalid seed parameter: " ++ s)

parseStart :: String -> Int
parseStart = parseIntParam "Password start:"

parseLength :: String -> Int
parseLength = parseIntParam "Password length:"

parseIntParam :: String -> String -> Int
parseIntParam prefix s = case stripPrefix prefix s of
  Just value -> read value
  Nothing -> error ("Invalid parameter '" ++ s ++ "' for prefix '" ++ prefix ++ "'")

main :: IO ()
main = do
  input <- readInputLines 8
  let (seed, start, len) = case input of
        [p1, p2, p3] -> (parseSeed p1, parseStart p2, parseLength p3)
        _ -> error "Invalid input"
  let offset = 100_000_000_000_000
  print (part1 seed start len)
  print (part2 seed (start + offset) len)
