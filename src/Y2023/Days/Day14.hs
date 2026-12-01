-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day14 (day14) where

import Text.Megaparsec (many, sepEndBy, anySingleBut)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many $ anySingleBut ('\n')) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day14 :: IO (Int, Int)
day14 = do
  content <- readFile "src/Y2023/inputs/day14.txt"
  pure $ parse' content $ run <$> pInput
