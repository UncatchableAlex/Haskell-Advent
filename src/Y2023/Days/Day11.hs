-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day11 (day11) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day11 :: IO (Int, Int)
day11 = do
  content <- readFile "src/Y2023/inputs/day11.text"
  pure $ parse' content $ run <$> pInput
