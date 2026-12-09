module Main where

import Data.Char (intToDigit)
import Numeric (showOct)
import qualified Data.Set as Set

import Aoc (readInput)

data Button = Append Int | Multiply Int | Divide Int | Replace Int Int | Oct | Backspace
  deriving (Show, Eq)

cartesianProduct :: Int -> [Button] -> [[Button]]
cartesianProduct maxSize buttons = concatMap (sequencesOf buttons) [0 .. maxSize]
  where
    sequencesOf :: [Button] -> Int -> [[Button]]
    sequencesOf _ 0 = [[]]
    sequencesOf bs k = [b : s | b <- bs, s <- sequencesOf bs (k - 1)]

press :: Int -> Button -> Int
press value button = case button of
  Append i -> case value of
    0 -> i
    j -> 10 * j + i
  Multiply i -> value * i
  Divide i -> value `div` i
  Replace src dst -> read (map (\c -> if c == intToDigit src then intToDigit dst else c) (show value))
  Oct -> read (showOct value "") :: Int
  Backspace -> value `div` 10

part1 :: [Button] -> Int
part1 input = sum $ Set.fromList $ map (foldl' press 0) (cartesianProduct 3 input)

removeBrackets :: String -> String
removeBrackets s = init (drop 1 s)

parseButton :: String -> Button
parseButton "oct" = Oct
parseButton "bksp" = Backspace
parseButton ('*' : n) = Multiply (read n)
parseButton ('/' : n) = Divide (read n)
parseButton s = case break (== '-') s of
  (a, '-' : '>' : b) -> Replace (read a) (read b)
  _ -> Append (read s)

main :: IO ()
main = do
  input <- readInput 5
  let buttons = map (parseButton . removeBrackets) (words input)
  print buttons
  print (part1 buttons)
