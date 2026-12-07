module Main where

import Aoc (readInputLines)
import Data.List (find)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe)

minInstructions :: String -> Int
minInstructions barcode = fromMaybe len (find canPrint [1 .. len])
  where
    len = length barcode
    indexed = zip [0 ..] barcode
    canPrint :: Int -> Bool
    canPrint size = all matches knownColors
      where
        knownColors = [(i `mod` size, c) | (i, c) <- indexed, c /= '?']
        instructions = Map.fromList knownColors
        matches (slot, color) = Map.lookup slot instructions == Just color

part1 :: [String] -> Int
part1 barcodes = sum (map minInstructions barcodes)

part2 :: String -> Int
part2 = minInstructions

main :: IO ()
main = do
  barcodes <- readInputLines 4
  let barcode = concat barcodes
  print (part1 barcodes)
  print (part2 barcode)
