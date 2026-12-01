module Y2023.Days.Day12 (day12) where

import Data.Array
import Text.Megaparsec (oneOf, sepBy, sepEndBy, some)
import Text.Megaparsec.Char (char, eol, space)
import Text.Megaparsec.Char.Lexer (decimal)
import Util.Parsers (Parser, parse')

pInput :: Parser [([Char], [Int])]
pInput = sepEndBy pLine eol
  where
    pLine = (,) <$> (some $ oneOf "?.#") <*> (space *> sepBy decimal (char ','))

part1 :: [([Char], [Int])] -> Int
part1 = sum . map (uncurry calcLine)
  where
    calcLine :: [Char] -> [Int] -> Int
    calcLine lets nums = memo ! (0, 0)
      where
        n = length lets -- i tracks
        m = length nums -- j tracks
        memo = listArray ((0, 0), (n, m)) [f i j | i <- [0 .. n], j <- [0 .. m]]
        f i j
          | i == n && j < m = 0
          | i <= n && j == m = fromEnum $ not $ any (== '#') (drop i lets)
          | length (s : ss) >= x
              && all (`elem` "#?") (take x (s : ss))
              && all (`elem` "?.") (drop x $ take (x + 1) (s : ss)) =
              memo ! (min n (i + x + 1), j + 1) + (fromEnum $ s /= '#') * memo ! (i + 1, j)
          | s == '#' = 0
          | otherwise = memo ! (i + 1, j)
          where
            s = lets !! i
            ss = drop (i + 1) lets
            x = nums !! j

part2 :: [([Char], [Int])] -> Int
part2 = part1 . (map transform)
  where
    transform (ss, xs) = (init $ concat $ replicate 5 (ss ++ "?"), concat $ replicate 5 xs)

day12 :: IO (Int, Int)
day12 = do
  content <- readFile "src/Y2023/inputs/day12.txt"
  let d1 = parse' content $ part1 <$> pInput
  let d2 = parse' content $ part2 <$> pInput
  pure $ (d1, d2)
