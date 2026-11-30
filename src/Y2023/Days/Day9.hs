-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day9 (day9) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day9 :: IO (Int, Int)
day9 = do
  content <- readFile "src/Y2023/inputs/day9.text"
  pure $ parse' content $ run <$> pInput
