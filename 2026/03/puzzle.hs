

openInput :: FilePath -> IO [String]
openInput path =
  fmap lines content
  where content = readFile path

filterMap :: (a -> Maybe b) -> [a] -> [b]
filterMap _ [] = []
filterMap f (x:q) =
  case f x of
    Just y -> y:filterMap f q
    Nothing -> filterMap f q


-- gives the list of indexes where there is a '#'
indexesLine :: Int -> String -> [Int]
indexesLine _ [] = []
indexesLine i (x:q)
  | x == '#'  = i:indexesLine (i+1) q
  | otherwise = indexesLine (i+1) q


indexes :: [String] -> [[Int]]
indexes = map (indexesLine 0)


-- given a line of index i, gives a list of (j, a, b) where, if tab[j][a] and
-- tab[j][b] are '#', then a new square was found
expectedPositionsLine :: Int -> [Int] -> [(Int, Int, Int)]
expectedPositionsLine _ [] = []
expectedPositionsLine i (x:q) = map (\y -> (i+y-x, x, y)) q ++ expectedPositionsLine i q


expectedPositions :: Int -> [[Int]] -> [(Int, Int, Int)]
expectedPositions _ [] = []
expectedPositions i (x:q) =
  expectedPositionsLine i x ++ expectedPositions (i+1) q


-- index, line, counter, expected trees
countSquaresLine :: Int -> [Int] -> Int -> [(Int, Int, Int)] -> Int
countSquaresLine _ _ c [] = c
countSquaresLine j l c ((i, a, b):q)
  | i /= j    = countSquaresLine j l c q
  | ca && cb  = countSquaresLine j l (c+1) q
  | otherwise = countSquaresLine j l c q
    where ca = a `elem` l
          cb = b `elem` l


-- index, lines, expected trees, counter
countSquares :: Int -> [[Int]] -> [(Int, Int, Int)] -> Int -> Int
countSquares _ [] _ c = c
countSquares i (x:q) expected c =
  countSquares (i+1) q expected (countSquaresLine i x c expected)


solvePartOne :: [String] -> Int
solvePartOne l =
  let lines = indexes l in
  let expectedTrees = expectedPositions 0 lines in
  countSquares 0 lines expectedTrees 0

-- given (i, j), n, k, k1 and a list of trees, returns 1 if the square whose
-- sides are of Manhattan length k with a vertical offset of k1 has all its
-- vertices in the forest, and 0 otherwise
verticesFromVertice :: (Int, Int) -> Int -> Int -> [[Int]] -> Int -> Int
verticesFromVertice (i, j) n k positions k1
  | withinRange && exists = 1
  | otherwise             = 0
  where k2 = k - k1
        (i1, j1) = (i+k2, j+k1)
        (i2, j2) = (i+k, j+k1-k2)
        (i3, j3) = (i+k1, j-k2)
        l = [i1, j1, i2, j2, i3, j3]
        withinRange = all (<n) [i1, i2, i3] && all (>=0) l
        exists = all (\(i, j) -> j `elem` (positions !! i)) [(i1, j1), (i2, j2), (i3, j3)]

-- given (i, j), n and k, gives the number of squares whose sides are of
-- Manhattan length k, if those squares exists in the forest
kSquaresFromVertice :: (Int, Int) -> Int -> [[Int]] -> Int -> Int
kSquaresFromVertice (i, j) n positions k =
  sum (map (verticesFromVertice (i, j) n k positions) [1..k])

-- given (i, j) and n, gives the number of squares having (i, j) as the top
-- vertice, if those squares are within the forest
squaresFromVertice :: (Int, Int) -> Int -> [[Int]] -> Int
squaresFromVertice (i, j) n positions =
  sum (map (kSquaresFromVertice (i, j) n positions) [1..(2*n)])

countSquaresPart2 :: Int -> [[Int]] -> Int -> Int -> Int
countSquaresPart2 _ [] _ c = c
countSquaresPart2 i ([]:qq) n c = countSquaresPart2 (i+1) qq n c
countSquaresPart2 i ((j:q):qq) n c =
  let newSquares = squaresFromVertice (0, j) (n-i) (q:qq) in
  countSquaresPart2 i (q:qq) n (c + newSquares)

-- it takes 6 seconds on my computer. That’s a lot, but I did lots of
-- optimisations! I took it down to 6 seconds starting from… 53 seconds!
solvePartTwo :: [String] -> Int -> Int
solvePartTwo l n = countSquaresPart2 0 positions n 0
  where positions = indexes l

main =
  do input <- openInput "input"
     print (solvePartOne input)
     print (solvePartTwo input (length input))

