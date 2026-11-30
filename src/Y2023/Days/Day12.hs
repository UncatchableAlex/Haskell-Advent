-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day12 (day12) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day12 :: IO (Int, Int)
day12 = do
  content <- readFile "src/Y2023/inputs/day12.text"
  pure $ parse' content $ run <$> pInput
