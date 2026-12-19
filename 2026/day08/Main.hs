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

part1 :: String -> Int -> Int -> String
part1 seed start len = (take len . drop (start - 1) . generate seed) (start + len)

parseSeed :: String -> String
parseSeed s = case words s of
  ["Seed:", seed] -> seed
  _ -> error ("Invalid seed parameter: " ++ s)

parseStart :: String -> Int
parseStart s = parseIntParam "Password start:" s

parseLength :: String -> Int
parseLength s = parseIntParam "Password length:" s

parseIntParam :: String -> String -> Int
parseIntParam prefix s = case stripPrefix prefix s of
  Just value -> read value
  _ -> error ("Invalid parameter '" ++ s ++ "' for prefix '" ++ prefix ++ "'")

main :: IO ()
main = do
  input <- readInputLines 8
  let (seed, start, len) = case input of
        [p1, p2, p3] -> (parseSeed p1, parseStart p2, parseLength p3)
        _ -> error "Invalid input"
  print (part1 seed start len)
