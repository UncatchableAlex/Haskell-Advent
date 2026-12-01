-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2026.Days.Day3 (day3) where

import Text.Megaparsec (many, sepEndBy, anySingleBut)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many $ anySingleBut ('\n')) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day3 :: IO (Int, Int)
day3 = do
  content <- readFile "src/Y2026/inputs/day3.txt"
  pure $ parse' content $ run <$> pInput
