module Y2026.Days.Day5 (day5) where

import Data.Array
import Data.List (nub)
import Numeric (showOct)
import Text.Megaparsec (choice, chunk, sepBy, try)
import Text.Megaparsec.Char (char, eol)
import Text.Megaparsec.Char.Lexer (decimal)
import Util.Parsers (Parser, parse')

pInput :: Parser [Int -> Int]
pInput = sepBy (char '[' *> pInner <* char ']') (char ' ') <* eol
  where
    -- replace digits of 'x' with 'y' in 'a'
    replace :: Int -> Int -> Int -> Int
    replace x y a
      | x == 0 && a `mod` 10 == 0 = replace' x y (a + y)
      | otherwise = replace' x y a

    replace' x y a
      | a == 0 = 0
      | lst == x = y + rec
      | otherwise = lst + rec
      where
        rec = 10 * replace' x y (a `div` 10)
        lst = a `mod` 10

    pInner :: Parser (Int -> Int)
    pInner =
      choice
        -- parse replacement button, A->B
        [ try $ replace <$> (decimal <* chunk "->") <*> decimal,
          -- parse digit button, A
          (\i x -> 10 * x + i) <$> (decimal),
          -- parse multiplication button, *A
          (\i x -> x * i) <$> (char '*' *> decimal),
          -- parse division button, /A
          (\i x -> x `div` i) <$> (char '/' *> decimal),
          -- parse oct button
          pure (\x -> read (showOct x $ "") :: Int) <* chunk "oct",
          -- parse bksp button
          pure (`div` 10) <* chunk "bksp"
        ]

-- just combine every 3 possible combos of our buttons
part1 :: [Int -> Int] -> Int
part1 fs = sum $ nub $ [(f3 . f2 . f1) 0 | f1 <- fs, f2 <- fs, f3 <- fs]

-- standard bfs search with a "visited" array. Nothing fancy...
part2 :: [Int -> Int] -> Int
part2 fs = sum $ map fst $ filter snd $ zip [0 ..] res
  where
    res = elems $ go 0 $ listArray (0, 9999) $ replicate 10000 False

    go :: Int -> Array Int Bool -> Array Int Bool
    go curr memo
      -- base case where the number got too big:
      | curr > 9999 = memo
      -- base case where we've already seen this number:
      | memo ! curr = memo
      -- We recurse on every button:
      | otherwise = foldl' (\memo' f -> go (f curr) memo') (memo // [(curr, True)]) fs

day5 :: IO (Int, Int)
day5 = do
  content <- readFile "src/Y2026/inputs/day5.txt"
  let run = (\a -> (part1 a, part2 a)) <$> pInput
  pure $ parse' content $ run
