module Y2025 (days) where

import Y2025.Days.Day1 (day1)
import Y2025.Days.Day2 (day2)
import Y2025.Days.Day3 (day3)
import Y2025.Days.Day4 (day4)
import Y2025.Days.Day5 (day5)
import Y2025.Days.Day6 (day6)
import Y2025.Days.Day7 (day7)
import Y2025.Days.Day8 (day8)
import Y2025.Days.Day9 (day9)
import Y2025.Days.Day10 (day10)
import Y2025.Days.Day11 (day11)

days :: [IO (Int, Int)]
days =
  [ day1
  , day2
  , day3
  , day4
  , day5
  , day6
  , day7
  , day8
  , day9
  , day10
  , day11
  ]