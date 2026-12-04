module Y2026.Days.Day4 (day4) where

import Data.Array (Array, listArray, (!))
import Data.List (find, nub)
import Text.Megaparsec (oneOf, sepEndBy, some)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')
import Util.Util (nofail)

pInput :: Parser [[Char]]
pInput = sepEndBy (some $ oneOf "roygbv?") eol

part1 :: [[Char]] -> Int
part1 barcodes = sum $ map shortestRepeat barcodes
  where
    shortestRepeat bc =
      let len = length bc
          arr = listArray (0, len - 1) bc
       in nofail $ find (goodSeqLength arr) [1 .. len]

    -- answer the decision problem: is a pattern length of i sufficient to
    -- represent the barcode represented by arr??
    goodSeqLength :: Array Int Char -> Int -> Bool
    goodSeqLength arr i = all identicalAcrossHops [0 .. i - 1]
      where
        len = length arr
        maxi = i * (len `div` i)

        -- are they identical, the elements spaced i units apart and offset by j?
        identicalAcrossHops j =
          let hopSet = nub [arr ! k | k <- [j, j + i .. maxi + j], k < len]
           in length hopSet == 1 || (length hopSet == 2 && '?' `elem` hopSet)

day4 :: IO (Int, Int)
day4 = do
  content <- readFile "src/Y2026/inputs/day4.txt"
  let run = (\a -> (part1 a, part1 $ [concat a])) <$> pInput
  pure $ parse' content $ run
