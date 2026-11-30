-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2026.Days.Day3 (day3) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day3 :: IO (Int, Int)
day3 = do
  content <- readFile "src/Y2026/inputs/day3.text"
  pure $ parse' content $ run <$> pInput
