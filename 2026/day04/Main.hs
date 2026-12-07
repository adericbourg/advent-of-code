module Main where

import Aoc (readInputLines, readInput)
import Data.List (find)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe)

minInstructions :: String -> Int
minInstructions barcode = fromMaybe len (find canPrint [1 .. len])
  where
    len = length barcode
    indexed = zip [0 ..] barcode
    canPrint :: Int -> Bool
    canPrint k = all match known
      where
        known = filter (\(_, c) -> c /= '?') (map (\(i, c) -> (i `mod` k, c)) indexed)
        ref = Map.fromList known
        match (key, color) = Map.lookup key ref == Just color

part1 :: [String] -> Int
part1 barcodes = sum (map minInstructions barcodes)

part2 :: String -> Int
part2 = minInstructions

trim :: String -> String
trim = filter (\c -> c /= '\n')

main :: IO ()
main = do
  barcodes <- readInputLines 4
  text <- readInput 4
  let barcode = trim text
  print (part1 barcodes)
  print (part2 barcode)
