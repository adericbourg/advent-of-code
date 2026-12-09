module Main where

import Aoc (readInput)
import Data.Char (intToDigit)
import Data.Set qualified as Set
import Numeric (showOct)

data Button = Append Int | Multiply Int | Divide Int | Replace Int Int | Oct | Backspace
  deriving (Show, Eq)

sequencesUpTo :: Int -> [Button] -> [[Button]]
sequencesUpTo maxSize buttons = concatMap sequencesOf [0 .. maxSize]
  where
    sequencesOf :: Int -> [[Button]]
    sequencesOf 0 = [[]]
    sequencesOf k = [b : s | b <- buttons, s <- sequencesOf (k - 1)]

press :: Int -> Button -> Int
press value (Append i) = 10 * value + i -- assuming `i` is a single digit
press value (Multiply i) = value * i
press value (Divide i) = value `div` i
press value (Replace src dst) = read (map replaceDigit (show value))
  where
    replaceDigit :: Char -> Char
    replaceDigit c
      | c == intToDigit src = intToDigit dst
      | otherwise = c
press value Oct = read (showOct value "")
press value Backspace = value `div` 10

part1 :: [Button] -> Int
part1 buttons = sum $ Set.fromList $ map (foldl' press 0) (sequencesUpTo 3 buttons)

part2 :: [Button] -> Int
part2 buttons = sum $ reachable (Set.singleton 0) [0]
  where
    maxDisplay = 9999
    reachable :: Set.Set Int -> [Int] -> Set.Set Int
    reachable visited [] = visited
    reachable visited (v : rest) = reachable newVisited (Set.toList discovered ++ rest)
      where
        discovered = Set.fromList [n | n <- map (press v) buttons, Set.notMember n visited, n <= maxDisplay]
        newVisited = Set.union visited discovered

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
  print (part1 buttons)
  print (part2 buttons)
