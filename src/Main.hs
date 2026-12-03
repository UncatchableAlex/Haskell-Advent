module Main where

-- import Y2023 (days)
import Y2024 (days)

-- import Y2025 (days)

-- import Y2026 (days)

main :: IO ()
main = mapM_ printDay $ zip days [1 .. 25]
  where
    printDay :: (IO (Int, Int), Int) -> IO ()
    printDay (x, i) = x >>= (\y -> print ("Day " ++ (show i) ++ ":  " ++ show y))
