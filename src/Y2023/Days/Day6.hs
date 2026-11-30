-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day6 (day6) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day6 :: IO (Int, Int)
day6 = do
  content <- readFile "src/Y2023/inputs/day6.text"
  pure $ parse' content $ run <$> pInput
