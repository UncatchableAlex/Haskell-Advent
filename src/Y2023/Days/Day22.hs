-- ADVENT TEMPLATE. MODIFY TO SOLVE
--

module Y2023.Days.Day22 (day22) where

import Text.Megaparsec (many, sepEndBy, anySingleBut)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')

pInput :: Parser [[Char]]
pInput = sepEndBy (many $ anySingleBut ('\n')) eol

run :: [[Char]] -> (Int, Int)
run _ = (1, 1)

day22 :: IO (Int, Int)
day22 = do
  content <- readFile "src/Y2023/inputs/day22.txt"
  pure $ parse' content $ run <$> pInput
