module Y2023.Days.Day1 (day1) where

import Data.Char (digitToInt, isNumber)
import Data.Foldable (find)
import Text.Megaparsec (sepEndBy, some)
import Text.Megaparsec.Char (alphaNumChar, eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (some alphaNumChar) eol

part1 :: [[Char]] -> Int
part1 = sum . map runLine
  where
    runLine :: [Char] -> Int
    runLine line = (getDigit $ reverse line) + (10 * getDigit line)

    getDigit :: [Char] -> Int
    getDigit line = case (fmap digitToInt $ find isNumber line) of
      Just x -> x
      Nothing -> error "no numbers on line"

part2 :: [[Char]] -> Int
part2 = sum . map runLine
  where
    -- run "getDigit" once in the forward direction and once in the backward direction
    runLine :: [Char] -> Int
    runLine line = getDigit (reverse) (reverse line) + (10 * getDigit (id) line)

    nums = ["one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "_", "1", "2", "3", "4", "5", "6", "7", "8", "9"]

    -- a function that find the index of the first match from nums in the given string run for every line in the input
    getDigit :: ([Char] -> [Char]) -> [Char] -> Int
    getDigit f (x : rest) =
      let maybeIdx = find (\(n, _) -> f n == take (length n) (x : rest)) $ zip nums [1 ..]
       in case maybeIdx of
            Just (_, i) -> i `mod` 10
            Nothing -> getDigit f rest
    getDigit _ _ = error "No numbers on line"

day1 :: IO (Int, Int)
day1 = do
  content <- readFile "src/Y2023/inputs/day1.txt"
  let run x = (part1 x, part2 x)
  pure $ parse' content $ run <$> pInput
