module Y2026.Days.Day8 (day8, part1, part2) where

import Debug.Trace (trace)
import Text.Megaparsec (chunk, some)
import Text.Megaparsec.Char (eol, letterChar)
import Text.Megaparsec.Char.Lexer (decimal)
import Util.Parsers (Parser, parse')

pInput :: Parser (String, Int, Int)
pInput =
  (,,)
    <$> (chunk "Seed: " *> (some letterChar) <* eol)
    <*> (chunk "Password start: " *> decimal <* eol)
    <*> (chunk "Password length: " *> decimal <* eol)

part1 :: String -> Int -> Int -> String
part1 str start len = go str 1
  where
    go partial i
      | length partial > start + len = take len $ drop (start - 1) partial
      | otherwise =
          let partial' = partial ++ (reverse $ take i $ drop (i - 1) partial)
           in go partial' (i + 1)

part2 :: String -> Int -> Int -> String
part2 str start len = map back [start - m .. start + len - m - 1]
  where
    m = length str
    cutoff = t 10

    -- solve the first few steps naively
    go part i
      | length part > cutoff + length str = take cutoff $ drop (length str) part
      | otherwise =
          let part' = part ++ (reverse $ take i $ drop (i - 1) part)
           in go part' (i + 1)

    -- naive solution for the first few digits
    partial = go str 1

    -- the inverse of the triangle number x
    inv :: Double -> Double
    inv x = (-1 + sqrt (1 + 8 * x)) / 2

    -- the nth triangle number
    t :: Int -> Int
    t n = ((n + 1) * n) `div` 2

    -- find where the index landed on the previous "step"
    back :: Int -> Char
    back i
      | i < cutoff = partial !! (i - 1)
      | otherwise = back next
      where
        steps = ceiling $ inv $ fromIntegral i

        -- distance of the ith character from the end of the step
        -- this distance should match where the character was from the start of the previous step
        di = (t $ fromInteger $ steps) - i
        next = fromIntegral steps + di - m

day8 :: IO (Int, Int)
day8 = do
  content <- readFile "src/Y2026/inputs/day8.txt"
  let run = (\(str, start, len) -> trace (show (part1 str start len, part2 str (start + 100000000000000) len)) (-1, -1)) <$> pInput
  pure $ parse' content $ run
