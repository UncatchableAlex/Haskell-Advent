module Y2026.Days.Day7 (day7) where

import qualified Data.Array as A
import Data.Either (fromLeft)
import Data.List (elemIndex, nub)
import qualified Data.Map.Lazy as M
import Data.Maybe (fromJust)
import Data.Ratio
import Debug.Trace (trace)
import Text.Megaparsec (choice, chunk, sepEndBy, some)
import Text.Megaparsec.Char (alphaNumChar, char, eol)
import Text.Megaparsec.Char.Lexer (decimal, signed)
import Util.LA (backSub, gausselim)
import Util.Parsers (Parser, parse')
import Util.Util (arrayify2d)

data Location
  = Relative String String Integer Integer
  | Between String String String
  | Absolute String Integer Integer
  | ToLeft String String String
  | ToRight String String String
  deriving (Show, Eq)

type Coord = (Int, Int)

type LocMap = M.Map [Char] (Either [Location] Coord)

-- findMaybe :: (a -> Maybe b) -> [a] -> Maybe b
-- findMaybe f xs = listToMaybe $ mapMaybe f xs
--
-- relId :: Location -> (String, [String])
-- relId (Between to a b) = (to, sort [a, b]) -- to = mid(a, b)
-- relId (ToLeft to a b) = (a, sort [to, b]) -- to = 2a − b  ⇔  a = mid(to, b)
-- relId (ToRight to a b) = (b, sort [to, a]) -- to = 2b − a  ⇔  b = mid(to, a)
-- relId (Relative to from _ _) = ("", sort [to, from])
-- relId (Absolute to _ _) = (to, [])

pInput :: Parser LocMap
pInput = sepEndBy pLocation eol >>= (\ls -> pure $ M.map (\a -> Left a) $ M.fromListWith (++) $ concat ls)
  where
    pLocation :: Parser [(String, [Location])]
    pLocation = do
      key <- some alphaNumChar
      _ <- chunk " is "
      choice
        [ do
            _ <- chunk "at "
            x <- (signed (pure ()) decimal)
            _ <- char ','
            y <- signed (pure ()) decimal
            pure $ [(key, [Absolute key x y])],
          do
            x <- (signed (pure ()) decimal)
            _ <- char ','
            y <- signed (pure ()) decimal
            _ <- chunk " from "
            from <- some alphaNumChar
            pure [(key, [Relative key from x y])], -- , (from, [Relative from key (-1 * x) (-1 * y)])],
          do
            _ <- chunk "between "
            targ1 <- some alphaNumChar
            _ <- chunk " and "
            targ2 <- some alphaNumChar
            pure [(key, [Between key targ1 targ2])] -- , (key, [Between key targ2 targ1]), (targ1, [ToLeft targ1 key targ2]), (targ2, [ToRight targ2 targ1 key])]
        ]

-- part1 :: String -> [Location] -> Double
-- part1 k locs = a * 100000000 + b
--   where
--     (a, b) = m M.! k
--     m = M.fromList [f loc | loc <- locs]
--     f loc = case loc of
--       Absolute key x y -> (key, (x, y))
--       Relative key from x y ->
--         let (x', y') = m M.! from
--          in (key, (x + x', y + y'))
--       Between key targ1 targ2 ->
--         let (x1, y1) = m M.! targ1
--             (x2, y2) = m M.! targ2
--          in (key, ((x1 + x2) `div` 2, (y1 + y2) `div` 2))
--

part2Linear :: LocMap -> (String, String) -> (Int, Int)
part2Linear locm (p1, p2) = (100000000000 * getKey p1 0 + getKey p1 1, 100000000000 * getKey p2 0 + getKey p2 1)
  where
    getKey k j = round $ res A.! (idx k, j)
    res = backSub solved 2
    extractVar (Absolute k _ _) = [k]
    extractVar (Relative k1 k2 _ _) = [k1, k2]
    extractVar (Between k1 k2 k3) = [k1, k2, k3]
    extractVar x = trace ("mystery extract" ++ (show x)) $ []

    vars = nub $ concat $ map extractVar $ concat $ map (fromLeft []) $ M.elems locm
    locs = concat $ map (fromLeft []) $ M.elems locm
    n = length vars
    m = length locs
    emptyArr = arrayify2d $ replicate m $ replicate (n + 2) ((0 :: Integer) % 1)
    arr = emptyArr A.// (concat $ map (\(a, b) -> locToUpdate a b) $ zip [0 ..] locs)
    solved = gausselim arr 2
    idx k = fromJust $ elemIndex k vars
    locToUpdate :: Int -> Location -> [((Int, Int), Ratio Integer)]
    locToUpdate i (Absolute k x y) = [((i, idx k), 1 % 1), ((i, n), x % 1), ((i, n + 1), y % 1)]
    locToUpdate i (Relative k from x y) = [((i, idx k), 1), ((i, idx from), (-1)), ((i, n), x % 1), ((i, n + 1), y % 1)]
    locToUpdate i (Between k t1 t2) = [((i, idx k), 1 % 1), ((i, idx t1), (-1) % 2), ((i, idx t2), (-1) % 2)]
    locToUpdate _ _ = []

-- I'm going to leave this here just as a testament to my stuggle. I promise,
-- I tried hard to not use a matrix solve
-- part2 :: LocMap -> String -> Int
-- part2 lmap k = round $ finalX * 100000000 + finalY
--   where
--     (finalX, finalY) = fromRight (-1, -1) $ (finalMap !! 0) M.! k
--
--     finalMap = dropWhile (isLeft . (M.! k)) iterations
--
--     iterations = iterate' inferenceIteration lmap
--
--     inferenceIteration :: LocMap -> LocMap
--     inferenceIteration m = trace (show $ updates) $ M.union updates m
--       where
--         unknowns = concat $ lefts $ M.elems m
--         unknownKeys = map fst $ filter (\(_, v) -> isLeft v) $ M.assocs m
--         acyclicSols = filter (isRight . snd) $ map (step m) unknowns
--         cyclicSol = case find (isRight . snd) $ map (solveCycle m) unknownKeys of
--           Just x -> x
--           Nothing -> error $ "stuck on:\n" ++ unlines [k ++ ": " ++ show locs | (k, Left locs) <- M.assocs m]
--         knowns = if length acyclicSols == 0 then [cyclicSol] else acyclicSols
--         updates = M.fromList knowns
--
--     -- solveCycle :: LocMap -> String -> (String, Either [Location] Coord)
--     -- solveCycle m key = undefined
--     --   where
--     --   fvars
--
--
--     solveCycle :: LocMap -> String -> (String, Either [Location] Coord)
--     solveCycle m key = case m M.! key of
--       Left locs -> fromMaybe (key, Left locs) $ do
--         (a, (x, y)) <- findMaybe (go []) locs
--         Just (key, Right (x / (1 - a), y / (1 - a)))
--       Right c -> (key, Right c)
--       where
--         go :: [(String, [String])] -> Location -> Maybe (Double, Coord)
--         go _ (Absolute k' x y) =
--           -- trace ("go with " ++ show (Absolute k' x y)) $
--           Just (0, (x, y))
--         go visited (Relative to from dx dy)
--           -- If we just "closed" the cycle, return the coefficient for "key"
--           | key == to && length visited > 0 = Just (1, (0, 0))
--           -- If our dependency graph has a cycle that doesn't depend on "key", then we can't solve
--           | rel `elem` visited = Nothing
--           -- Continue trying to "close" the cycle by finding a cyclic dependence on "key"
--           | otherwise =
--               -- trace ("go with " ++ show (Relative to from dx dy)) $
--               case m M.! from of
--                 Right (x, y) -> Just (0, (x + dx, y + dy))
--                 Left locs -> do
--                   (a, (x', y')) <- findMaybe (go (rel : visited)) locs
--                   Just (a, (dx + x', dy + y'))
--           where
--             rel = relId (Relative to from dx dy)
--         go visited (Between to targ1 targ2) =
--           -- trace ("go with " ++ show (Between to targ1 targ2)) $
--           go' visited (Between to targ1 targ2) (to, targ1, targ2) g
--           where
--             g a1 a2 x1 x2 y1 y2 = (0.5 * (a1 + a2), ((x1 + x2) * 0.5, (y1 + y2) * 0.5))
--         go visited (ToLeft to targ1 targ2) =
--           -- trace ("go with " ++ show (ToLeft to targ1 targ2)) $
--           go' visited (ToLeft to targ1 targ2) (to, targ1, targ2) g
--           where
--             g a1 a2 x1 x2 y1 y2 = (2 * a1 - a2, (2 * x1 - x2, 2 * y1 - y2))
--         go visited (ToRight to targ1 targ2) =
--           -- trace ("go with " ++ show (ToRight to targ1 targ2)) $
--           go' visited (ToRight to targ1 targ2) (to, targ1, targ2) g
--           where
--             g a1 a2 x1 x2 y1 y2 = (2 * a2 - a1, (2 * x2 - x1, 2 * y2 - y1))
--
--         go' visited loc (to, targ1, targ2) g
--           | key == to && length visited > 0 = Just (1, (0, 0))
--           | rel `elem` visited = Nothing
--           | otherwise = case (m M.! targ1, m M.! targ2) of
--               (Right (x1, y1), Right (x2, y2)) -> Just $ g 0 0 x1 x2 y1 y2
--               (Left locs, Right (x2, y2)) -> do
--                 (a1, (x1, y1)) <- findMaybe (go (rel : visited)) locs
--                 Just $ g a1 0 x1 x2 y1 y2
--               (Right (x1, y1), Left locs) -> do
--                 (a2, (x2, y2)) <- findMaybe (go (rel : visited)) locs
--                 Just $ g 0 a2 x1 x2 y1 y2
--               (Left locs1, Left locs2) -> do
--                 (a1, (x1, y1)) <- findMaybe (go (rel : visited)) locs1
--                 (a2, (x2, y2)) <- findMaybe (go (rel : visited)) locs2
--                 Just $ g a1 a2 x1 x2 y1 y2
--           where
--             rel = relId loc
--     --
--     step :: LocMap -> Location -> (String, Either [Location] Coord)
--     step m (Relative key from dx dy)
--       | Right (x, y) <- m M.! from = trace "right relative" (key, Right (x + dx, y + dy))
--       | otherwise = (key, m M.! key)
--     step m (Between key targ1 targ2)
--       | (Right (x1, y1), Right (x2, y2)) <- (m M.! targ1, m M.! targ2) = trace "right between" (key, Right ((x1 + x2) * 0.5, (y1 + y2) * 0.5))
--       | otherwise = (key, m M.! key)
--     step _ (Absolute key x1 x2) = (key, Right (x1, x2))
--     step m (ToLeft key targ1 targ2)
--       | (Right (x1, y1), Right (x2, y2)) <- (m M.! targ1, m M.! targ2) = trace "right toleft" (key, Right (2 * x1 - x2, 2 * y1 - y2))
--       | otherwise = (key, m M.! key)
--     step m (ToRight key targ1 targ2)
--       | (Right (x1, y1), Right (x2, y2)) <- (m M.! targ1, m M.! targ2) = trace "right toright" (key, Right (2 * x2 - x1, 2 * y2 - y1))
--       | otherwise = (key, m M.! key)
--
day7 :: IO (Int, Int)
day7 = do
  content <- readFile "src/Y2026/inputs/day7.txt"
  let run = (\a -> part2Linear a ("SHOVEL", "X")) <$> pInput
  -- pure $ parse' content run
  -- let grid = parse' content run
  -- writeFile "matrix.txt" grid
  pure $ parse' content run -- (-1, -1)
