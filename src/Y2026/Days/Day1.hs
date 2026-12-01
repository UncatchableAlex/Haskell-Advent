module Y2026.Days.Day1 (day1) where

import Data.Array
import Data.List (sortOn)
import Text.Megaparsec (sepEndBy)
import Text.Megaparsec.Char (eol)
import Text.Megaparsec.Char.Lexer (decimal)
import Util.Parsers (Parser, parse')

pInput :: Parser [Int]
pInput = sepEndBy decimal eol

run :: [Int] -> (Int, Int)
run xs = (partx reverse, partx id)
  where
    -- build a histogram array with buckets from 0 to 999. We know that
    -- all inputs are at most 3 digits, so we can get away with this approach. Otherwise,
    -- we would need a map (eww)
    hist = accumArray (+) 0 (0, 999) [(i, 1 :: Int) | i <- xs]

    -- sort our histogram by value in ascending order
    sorted = sortOn snd $ filter ((> 0) . snd) $ assocs hist

    -- take the product of the sorted histogram after applying f.
    partx f = product $ take 3 $ map fst $ f sorted

day1 :: IO (Int, Int)
day1 = do
  content <- readFile "src/Y2026/inputs/day1.txt"
  pure $ parse' content $ run <$> pInput
