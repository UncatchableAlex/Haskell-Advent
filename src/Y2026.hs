module Y2026 (days) where

import Y2026.Days.Day1 (day1)
import Y2026.Days.Day10 (day10)
import Y2026.Days.Day11 (day11)
import Y2026.Days.Day12 (day12)
import Y2026.Days.Day2 (day2)
import Y2026.Days.Day3 (day3)
import Y2026.Days.Day4 (day4)
import Y2026.Days.Day5 (day5)
import Y2026.Days.Day6 (day6)
-- import Y2026.Days.Day7 (day7)
import Y2026.Days.Day8 (day8)
import Y2026.Days.Day9 (day9)

days :: [IO (Int, Int)]
days =
  [ day1,
    day2,
    day3,
    day4,
    day5,
    day6,
    day1, -- day7,
    day8,
    day9,
    day10,
    day11,
    day12
  ]
