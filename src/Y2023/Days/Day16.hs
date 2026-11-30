-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day16 (day16) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day16 :: IO (Int, Int)
day16 = do
  content <- readFile "src/Y2023/inputs/day16.text"
  pure $ parse' content $ run <$> pInput
