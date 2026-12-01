-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2026.Days.Day2 (day2) where

import Text.Megaparsec (anySingleBut, many, sepEndBy, anySingleBut)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many $ anySingleBut ('\n')) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day2 :: IO (Int, Int)
day2 = do
  content <- readFile "src/Y2026/inputs/day2.txt"
  pure $ parse' content $ run <$> pInput
