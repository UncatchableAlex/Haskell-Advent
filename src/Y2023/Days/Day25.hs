-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day25 (day25) where

import Text.Megaparsec (many, sepEndBy, anySingleBut)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many $ anySingleBut ('\n')) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day25 :: IO (Int, Int)
day25 = do
  content <- readFile "src/Y2023/inputs/day25.txt"
  pure $ parse' content $ run <$> pInput
