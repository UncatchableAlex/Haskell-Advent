-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2026.Days.Day7 (day7) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day7 :: IO (Int, Int)
day7 = do
  content <- readFile "src/Y2026/inputs/day7.text"
  pure $ parse' content $ run <$> pInput
