module Y2026.Days.Day3 (day3) where

import Data.Array (Array, bounds, (!))
import qualified Data.Set as S
import Text.Megaparsec (oneOf, sepEndBy, some)
import Text.Megaparsec.Char (eol)
import Util.Parsers (Parser, parse')
import Util.Util (arrayify2d)

pInput :: Parser (Array (Int, Int) Char)
pInput = arrayify2d <$> sepEndBy (some $ oneOf ".#") eol

part1 :: Array (Int, Int) Char -> Int
part1 arr = sum $ map squaresWithTopLeftCornerOnRow [srow .. erow]
  where
    ((srow, scol), (erow, ecol)) = bounds arr
    rows = erow - srow
    -- count how many squares have upper-lefthand vertices on row i
    squaresWithTopLeftCornerOnRow i = sum $ do
      left <- [j | j <- [scol .. ecol], arr ! (i, j) == '#']
      -- if the horizontal difference between the top vertices exceeds
      -- the distance between the top of the square and the bottom of the grid,
      -- then the square is too big... The max size of a square is therefore
      -- defined as follows:
      let rightBound = min rows (rows + left - i)
      right <- [j | j <- [left + 1 .. rightBound], arr ! (i, j) == '#']
      let diff = right - left
      pure $ fromEnum $ arr ! (i + diff, left) == '#' && arr ! (i + diff, right) == '#'

part2 :: Array (Int, Int) Char -> Int
part2 arr = sum $ do
  (i, j) <- S.elems treeSet
  (ii, jj) <- S.elems treeSet
  let (diffi, diffj) = (i - ii, j - jj)
  pure $
    fromEnum $
      -- (i,j) is "above and to the left" of (ii,jj)
      (i <= ii && j < jj)
        -- the other two corners contain trees:
        && (i - diffj, j + diffi) `S.member` treeSet
        && (ii - diffj, jj + diffi) `S.member` treeSet
  where
    ((srow, scol), (erow, ecol)) = bounds arr
    treeSet = S.fromList [(i, j) | i <- [srow .. erow], j <- [scol .. ecol], arr ! (i, j) == '#']

day3 :: IO (Int, Int)
day3 = do
  content <- readFile "src/Y2026/inputs/day3.txt"
  let run = pInput >>= (\a -> pure $ (part1 a, part2 a))
  pure $ parse' content run
