import Data.List (zipWith, sortBy)
import Data.Bifunctor (first)
import Data.Maybe (fromJust)

openInput :: FilePath -> IO [[String]]
openInput path = do
  content <- readFile path
  return (map words (lines content))

filterMap :: (a -> Maybe b) -> [a] -> [b]
filterMap _ [] = []
filterMap f (x:q) =
  case f x of
    Just y -> y:filterMap f q
    Nothing -> filterMap f q

splitOnFirstOccurrence :: Eq a => [a] -> a -> ([a], [a])
splitOnFirstOccurrence [] _ = ([], [])
splitOnFirstOccurrence (x:q) e
  | x == e    = ([], q)
  | otherwise =
    let (a, b) = splitOnFirstOccurrence q e in
    (x:a, b)

data Location =
  At Int Int |
  From String Int Int |
  Between String String
    deriving Show

parseOneLine :: [String] -> Maybe (String, Location)
parseOneLine [s, "is", "at", coord] =
  Just (s, At x y)
    where (xs, ys) = splitOnFirstOccurrence coord ','
          x = read xs
          y = read ys
parseOneLine [s, "is", "between", s1, "and", s2] =
  Just (s, Between s1 s2)
parseOneLine [s, "is", offset, "from", s1] =
  Just (s, From s1 x y)
    where (xs, ys) = splitOnFirstOccurrence offset ','
          unsignedx = read (tail xs)
          unsignedy = read (tail ys)
          x = if head xs == '-' then negate unsignedx else unsignedx
          y = if head ys == '-' then negate unsignedy else unsignedy
parseOneLine _ = Nothing

parseInput :: [[String]] -> [(String, Location)]
parseInput = filterMap parseOneLine

findCoordinates :: Location -> [(String, Location)] -> Maybe (Int, Int)
findCoordinates (At x y) _ = Just (x, y)
findCoordinates (From s ox oy) locations = do
  location <- lookup s locations
  (x, y)   <- findCoordinates location locations
  return (x+ox, y+oy)
findCoordinates (Between s1 s2) locations = do
  loc1     <- lookup s1 locations
  loc2     <- lookup s2 locations
  (x1, y1) <- findCoordinates loc1 locations
  (x2, y2) <- findCoordinates loc2 locations
  return ((x1+x2) `div` 2, (y1+y2) `div` 2)

solvePartOne :: [(String, Location)] -> Maybe (Int, Int)
solvePartOne locations = do
  loc <- lookup "SHOVEL" locations
  findCoordinates loc locations

----- part 2
addToList :: [(String, Int)] -> String -> Int -> (Int, [(String, Int)])
addToList [] s i = (i+1, [(s, i)])
addToList ((x, j):q) s i
  | s == x    = (i, (x, j):q)
  | otherwise = (n, (x, j):l)
    where (n, l) = addToList q s i

enumerateUnknowns :: [(String, Location)] -> (Int, [(String, Int)])
enumerateUnknowns [] = (0, [])
enumerateUnknowns ((s, At _ _):q) =
  addToList list s num
    where (num, list) = enumerateUnknowns q
enumerateUnknowns ((s, From s1 _ _):q) =
  addToList list' s1 num'
    where (num, list) = enumerateUnknowns q
          (num', list') = addToList list s num
enumerateUnknowns ((s, Between s1 s2):q) =
  addToList list'' s2 num''
    where (num, list) = enumerateUnknowns q
          (num', list') = addToList list s num
          (num'', list'') = addToList list' s1 num'

type Row = ([Int], (Int, Int))

equationToMatrixLine :: (String, Location) -> Int -> [(String, Int)] -> Maybe Row
equationToMatrixLine (s, At i j) n unknowns = do
  idx <- lookup s unknowns
  return ([if k == idx then 1 else 0 | k <- [0..(n-1)]], (i, j))
equationToMatrixLine (s1, From s2 i j) n unknowns = do
  idx1 <- lookup s1 unknowns
  idx2 <- lookup s1 unknowns
  return ([if k == idx1 then 1 else if k == idx2 then (-1) else 0 | k <- [0..(n-1)]], (i, j))
equationToMatrixLine (s1, Between s2 s3) n unknowns = do
  idx1 <- lookup s1 unknowns
  idx2 <- lookup s2 unknowns
  idx3 <- lookup s3 unknowns
  return ([if k == idx1 then 2 else if k == idx2 || k == idx3 then -1 else 0 | k <- [0..(n-1)]], (0, 0))

equationsToMatrix :: [(String, Location)] -> ([(String, Int)], [Row])
equationsToMatrix locations =
  let (n, assoc) = enumerateUnknowns locations in
  (assoc, filterMap (\x -> equationToMatrixLine x n assoc) locations)

(*:) :: Int -> (Int, Int) -> (Int, Int)
a *: (i, j) = (a*i, a*j)

(+:) :: (Int, Int) -> (Int, Int) -> (Int, Int)
(i, j) +: (k, l) = (i+k, j+l)

(-:) :: (Int, Int) -> (Int, Int) -> (Int, Int)
(i, j) -: (k, l) = (i-k, j-l)

(/:) :: (Int, Int) -> Int -> (Int, Int)
(i, j) /: a = (i `div` a, j `div` a)

addRows :: Row -> Row -> Int -> Row
addRows (r1, k1) (r2, k2) lambda =
  (zipWith (\x y -> x + lambda * y) r1 r2, k1 +: (lambda *: k2))

addRowsForEchelon :: Row -> Row -> Row
addRowsForEchelon _ (0:q, k) = (q, k)
addRowsForEchelon r1 r2
  | (head . fst) r1 < 0 && (head . fst) r2 < 0 = first tail (addRows r2 r1 (-1))
  | (head . fst) r1 > 0 && (head . fst) r2 > 0 = first tail (addRows r2 r1 (-1))
  | otherwise                                  = first tail (addRows r2 r1 1)

multiplyRow :: Row -> Int -> Row
multiplyRow (r, k) lambda = (map (lambda *) r, lambda *: k)

multiplyRowByFactorDividedByHd :: Row -> Int -> Row
multiplyRowByFactorDividedByHd (r, k) lambda
  | a == 0    = (r, k)
  | otherwise = multiplyRow (r, k) (lambda `div` a)
    where a = head r

matrixEchelon :: [Row] -> [Row]
matrixEchelon [] = []
matrixEchelon (([], k):q) = ([], k):q
matrixEchelon ((a:q, k):qq)
  | a == 0    = (a:q, k) : matrixEchelon (map (\(_:q, k) -> (q, k)) qq)
  | otherwise =
    let factor    = foldl (\x y -> if y == 0 then x else lcm x y) a (map (head . fst) qq)
        newSystem = map (`multiplyRowByFactorDividedByHd` factor) qq
        row1      = multiplyRowByFactorDividedByHd (a:q, k) factor
     in row1 : matrixEchelon (map (addRowsForEchelon row1) newSystem)


solveFromEchelon :: [Row] -> Int -> [(Int, (Int, Int))]
solveFromEchelon [] _ = []
solveFromEchelon ((x:q, k):qq) i =
  let others    = solveFromEchelon qq (i+1)
      sumOthers =
        foldl
          (\(y, j) lambda -> ((lambda *: fromJust (lookup (i+j) others)) +: y, j+1))
          ((0, 0), 0) q
      myValue   = (k -: fst sumOthers) /: x in
  (i-1, myValue) : others

solvePartTwo :: [(String, Location)] -> (Int, Int)
solvePartTwo locations =
  let (assoc, matrix) = equationsToMatrix locations
      -- sort to have already a beginning of an echelon matrix
      echelon = matrixEchelon (sortBy (flip compare) matrix)
      solved = solveFromEchelon echelon 0
      idx = fromJust (lookup "X" assoc) in
  fromJust (lookup idx solved)

main =
  do input <- openInput "input"
     print (solvePartOne (parseInput input))
     print (solvePartTwo (parseInput input))

