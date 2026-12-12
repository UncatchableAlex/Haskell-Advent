module Util.LA (gausselim, matvec, backSub) where

import Data.Array (Array, (!), (//))
import qualified Data.Array as A
import Data.List (iterate')
import Data.Ratio
import Util.Util (arrayify2d)

-- https://en.wikipedia.org/wiki/Gaussian_elimination#Pseudocode
-- Due to purity constraints, this goes slow AF for big matrices.
-- A better implementation would use a map or (heaven forbid) ST
-- max input for 10 sec completion is roughly 1000x1000 or 10^6 elements
gausselim :: Array (Int, Int) Rational -> Int -> (Array (Int, Int) Rational, [Int])
gausselim ref augCols = helper 0 0 ref
  where
    ((_, _), (m, n')) = A.bounds ref
    n = n' - augCols -- ignore the augmented columns
    helper :: Int -> Int -> Array (Int, Int) Rational -> (Array (Int, Int) Rational, [Int])
    helper h k ref'
      | k > n || h > m = (ref', [k .. n])
      | x == 0 =
          let (a, frees) = helper h (k + 1) ref'
           in (a, k : frees)
      | otherwise = helper (h + 1) (k + 1) $ rule3Row swappedArr
      where
        (x, imax) = maximum [(abs $ ref' ! (i, k), i) | i <- [h .. m]]
        swappedArr = ref' // (concat [[strict (h, j) (ref' ! (imax, j)), strict (imax, j) (ref' ! (h, j))] | j <- [0 .. n']])

        f :: Int -> Array (Int, Int) Rational -> Rational
        f i a = a ! (i, k) / a ! (h, k)

        rule3Row :: Array (Int, Int) Rational -> Array (Int, Int) Rational
        rule3Row a =
          let update =
                concat $
                  [ ((i, k), 0) : [strict (i, j) (a ! (i, j) - (a ! (h, j) * fi)) | j <- [k + 1 .. n']]
                  | i <- [h + 1 .. m],
                    let fi = f i a,
                    fi /= 0
                  ]
           in a // update

        strict ix v = v `seq` (ix, v)

-- see https://en.wikipedia.org/wiki/Triangular_matrix#Forward_and_back_substitution
backSub :: (Array (Int, Int) Rational, [Int]) -> Int -> Array (Int, Int) Rational
backSub (ref, frees) augCols = snd (res !! 0)
  where
    ((_, _), (m, n')) = A.bounds ref
    n = n' + 1 - augCols

    initArr :: Array (Int, Int) Rational
    initArr = arrayify2d $ replicate n $ replicate augCols 0

    frees' = filter (< n) frees
    iStart = n - length frees' - 1 -- we want to skip the zero rows at the bottom
    res = dropWhile (\((_, j), _) -> j >= 0) $ iterate' acc ((iStart, n - 1), initArr)

    acc :: ((Int, Int), Array (Int, Int) Rational) -> ((Int, Int), Array (Int, Int) Rational)
    acc ((i, j), xs) =
      if j `elem` frees
        then ((i, j - 1), xs A.// [((j, k), 0) | k <- [0 .. augCols - 1]])
        else
          let update = [((j, k), (ref A.! (i, (n + k)) - dot xs i j (n + k)) / ref A.! (i, j)) | k <- [0 .. augCols - 1]]
           in ((i - 1, j - 1), xs A.// update)

    dot :: Array (Int, Int) Rational -> Int -> Int -> Int -> Rational
    dot xs i j p = sum [(xs A.! (k, p - n)) * (ref A.! (i, k)) | k <- [j + 1 .. n - 1]]

matvec :: (Num a) => Array (Int, Int) a -> Array Int a -> [a]
matvec a x =
  let ((mlo, nlo), (mhi, nhi)) = A.bounds a
   in [sum [a ! (i, j) * x ! j | j <- [nlo .. nhi]] | i <- [mlo .. mhi]]

-- print a 2d array
showRat2d :: Array (Int, Int) Rational -> String
showRat2d a =
  unlines
    [ unwords [pad (show (numerator (a ! (i, j)))) | j <- [c0 .. c1]]
    | i <- [r0 .. r1]
    ]
  where
    ((r0, c0), (r1, c1)) = A.bounds a
    w = maximum [length (show (numerator x)) | x <- A.elems a]
    pad s = replicate (w - length s) ' ' ++ s

show2d :: (Show a) => Array (Int, Int) a -> String
show2d a =
  unlines
    [ unwords [pad (show ((a ! (i, j)))) | j <- [c0 .. c1]]
    | i <- [r0 .. r1]
    ]
  where
    ((r0, c0), (r1, c1)) = A.bounds a
    w = maximum [length (show x) | x <- A.elems a]
    pad s = replicate (w - length s) ' ' ++ s

