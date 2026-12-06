module Y2026.Days.Day6 (day6) where

import Data.List (find, intersect, nub, (\\))
import qualified Data.Map as M
import Text.Megaparsec (sepBy, sepEndBy)
import Text.Megaparsec.Char (char, eol)
import Text.Megaparsec.Char.Lexer (decimal)
import Util.Parsers (Parser, parse')

pInput :: Parser (M.Map Int [Int])
pInput = ((M.fromListWith (++)) . concat) <$> sepEndBy pEdge eol
  where
    pEdge :: Parser [(Int, [Int])]
    pEdge = do
      x <- decimal
      _ <- char '-'
      ys <- sepBy decimal (char ',')
      pure $ (x, ys) : [(y, [x]) | y <- ys]

part1 :: M.Map Int [Int] -> Int
part1 m = center !! 0
  where
    -- exploit that the center is the only coordinate that has a manhattan distance of
    -- "sidelength" from all four corners
    center = foldl' intersect (M.keys m) sideLengthFromCorners

    -- get a list of all coordinates that are distance "sidelength" from a corner
    sideLengthFromCorners = map (withinDist sideLength) corners

    -- a list of corner coordinates
    corners = map fst $ filter ((== 2) . length . snd) $ M.assocs m

    -- the side Length is the manhattan distance between any two
    -- adjacent corners or any corner and the center coordinate
    sideLength = (round $ ((sqrt $ fromIntegral $ length m) :: Double)) - 1 :: Int

    -- get a list of all nodes exactly distance "dist" from node "a"
    withinDist dist a =
      let next = nub . concat . map (m M.!)
          acc (visited, curr) _ = (visited ++ curr, (next curr) \\ visited)
       in snd $ foldl' acc ([], [a]) [1 .. dist]

type Coord = (Int, (Int, Int))

-- Determine the location of a single corner using our knowledge of the edge width,
-- then trilaterate using that corner in conjunction with the given fixed points
part2 :: M.Map Int [Int] -> [Coord] -> Int -> Int
part2 m fixed target = 100000 * fst sol + snd sol
  where
    sol
      | length sols == 0 = error "solution undetermined"
      | length sols > 1 = error $ "solution overdetermined with possibilities: " ++ (show sols)
      | otherwise = sols !! 0

    -- trilaterate with our known corner
    sols = case pcCoord of
      Just c -> trilaterate m ((principalCorner, c) : fixed) target
      Nothing -> error "no coord found for principal corner"

    -- from the list of coordinates (from trilateration) describing the possible location of the principalCorner,
    -- only one coordinate has adjacent corners of distance sidelength that match entries in our candidateCorners
    -- list
    pcCoord =
      find
        ( \(x, y) ->
            any
              id
              [ all id $ map (`elem` candidateCorners) [(x - n, y - n), (x - n, y), (x, y - n)],
                all id $ map (`elem` candidateCorners) [(x + n, y + n), (x + n, y), (x, y + n)],
                all id $ map (`elem` candidateCorners) [(x + n, y - n), (x + n, y), (x, y - n)],
                all id $ map (`elem` candidateCorners) [(x - n, y + n), (x - n, y), (x, y + n)]
              ]
        )
        $ trilaterate m fixed principalCorner
    -- we will find the coordinates of this arbitrary corner:
    principalCorner = corners !! 0
    candidateCorners = concat $ map (trilaterate m fixed) $ drop 1 corners
    -- we calculate the corner labels and side length like in part 1
    corners = map fst $ filter ((== 2) . length . snd) $ M.assocs m
    n = (round $ ((sqrt $ fromIntegral $ length m) :: Double)) - 1 :: Int

-- given a graph of the grid and a list of known node coordinates, return a list of possible
-- locations of a target. We do this by finding the set intersection of each known coordinate's
-- manhattan set (ie, the set of points exactly d units away where d is the distance to the target).
trilaterate :: M.Map Int [Int] -> [Coord] -> Int -> [(Int, Int)]
trilaterate m fixed target = foldl' acc [] dists
  where
    dists = map (\(n, c) -> (c, dist 0 [n])) fixed
    acc ls (c, d) =
      if length ls == 0
        then manhattanSet c d
        else intersect ls $ manhattanSet c d

    -- generate a set of points of d manhattan distance from (x,y)
    manhattanSet (x, y) d = concat [[(x + dx, y - (d - abs dx)), (x + dx, y + (d - abs dx))] | dx <- [-d .. d]]

    -- simple dfs to find the distance to the target from any node in the "layer" list
    dist depth layer
      | target `elem` layer = depth
      | otherwise = dist (depth + 1) (nub $ concat $ map (m M.!) layer)

day6 :: IO (Int, Int)
day6 = do
  content <- readFile "src/Y2026/inputs/day6.txt"
  let fixed = [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))]
  let target = 2026
  let run = (\m -> (part1 m, part2 m fixed target)) <$> pInput
  pure $ parse' content run
