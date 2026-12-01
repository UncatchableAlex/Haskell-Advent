-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2026.Days.Day11 (day11) where

import Text.Megaparsec (many, sepEndBy, anySingleBut)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many $ anySingleBut ('\n')) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day11 :: IO (Int, Int)
day11 = do
  content <- readFile "src/Y2026/inputs/day11.txt"
  pure $ parse' content $ run <$> pInput
