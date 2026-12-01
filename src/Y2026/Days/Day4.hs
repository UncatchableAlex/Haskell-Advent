-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2026.Days.Day4 (day4) where

import Text.Megaparsec (many, sepEndBy, anySingleBut)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many $ anySingleBut ('\n')) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day4 :: IO (Int, Int)
day4 = do
  content <- readFile "src/Y2026/inputs/day4.txt"
  pure $ parse' content $ run <$> pInput
