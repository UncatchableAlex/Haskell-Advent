-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day23 (day23) where

import Text.Megaparsec (many, sepEndBy)
import Text.Megaparsec.Char (eol, letterChar)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many letterChar) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day23 :: IO (Int, Int)
day23 = do
  content <- readFile "src/Y2023/inputs/day23.text"
  pure $ parse' content $ run <$> pInput
