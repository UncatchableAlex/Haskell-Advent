module Y2025.Days.Day4 where

import Data.Array (Array)
import qualified Data.Array as A
import Text.Megaparsec (choice, sepEndBy, some)
import Text.Megaparsec.Char (char, eol)
import Util.Parsers (Parser, parse')
import Util.Util (arrayify2d, count, get2dArrayNeighbors)

pInput :: Parser (Array (Int, Int) Char)
pInput = arrayify2d <$> sepEndBy (some $ choice [char '@', char '.']) eol

forkliftableRolls :: Array (Int, Int) Char -> (Int, Int) -> Bool
forkliftableRolls arr i = (arr A.! i == '@') && ((< 4) . length . filter (== '@') $ map snd $ get2dArrayNeighbors arr i)

removeForkliftableRolls :: Array (Int, Int) Char -> Int
removeForkliftableRolls arr
  | length flrs == 0 = 0
  | otherwise = (length flrs) + removeForkliftableRolls arr'
  where
    flrs = filter (forkliftableRolls arr) (A.indices arr)
    arr' = arr A.// [(i, '.') | i <- flrs]

day4 :: IO (Int, Int)
day4 = do
  content <- readFile "src/Y2025/inputs/day4.txt"
  let parsed = parse' content pInput
  let p1 = count (forkliftableRolls parsed) (A.indices parsed)
      p2 = removeForkliftableRolls parsed
  pure (p1, p2)
