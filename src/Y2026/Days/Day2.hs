module Y2026.Days.Day2 (day2) where

import Data.List (elemIndex, sortOn)
import Data.Maybe (catMaybes)
import Util.Util (nofail)

part2 :: [Char] -> Int
part2 colors = part1 $ sortOn (\x -> nofail $ elemIndex x "rvbgyo") colors

part1 :: [Char] -> Int
part1 colors = fst $ foldl' f (0, 0) indices
  where
    indices = catMaybes $ map (`elemIndex` "roygbv") colors
    f (acc, pos) next = (acc + next - pos + 6 * (fromEnum $ next <= pos), next)

day2 :: IO (Int, Int)
day2 = do
  content <- readFile "src/Y2026/inputs/day2.txt"
  let delined = init content
  pure (part1 delined, part2 delined)
