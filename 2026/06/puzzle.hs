import GHC.Float
import Data.Maybe
import Data.Bifunctor

openInput :: FilePath -> IO [String]
openInput path =
  fmap lines content
  where content = readFile path


splitOnFirstOccurrence :: Eq a => [a] -> a -> ([a], [a])
splitOnFirstOccurrence [] _ = ([], [])
splitOnFirstOccurrence (x:q) e
  | x == e    = ([], q)
  | otherwise =
    let (a, b) = splitOnFirstOccurrence q e in
    (x:a, b)

split :: Eq a => [a] -> a -> [[a]] -> [[a]]
split [] _ acc = reverse (map reverse acc)
split (x:q) e acc
  | x == e    = split q e ([]:acc)
  | otherwise =
    case acc of
      []   -> split q e [[x]]
      l:q' -> split q e ((x:l):q')

parseOneLine :: String -> (Int, [Int])
parseOneLine s =
  let (left, right) = splitOnFirstOccurrence s '-'
      numberLeft    = read left
      numbersRight  = map read (split right ',' [[]])
  in (numberLeft, numbersRight)

parseInput :: [String] -> [(Int, [Int])]
parseInput = map parseOneLine

insert :: Ord a => a -> [a] -> [a]
insert e [] = [e]
insert e (x:q)
  | x < e     = x : insert e q
  | x == e    = x:q
  | otherwise = e:x:q

addEdge :: [(Int, [Int])] -> Int -> Int -> [(Int, [Int])]
addEdge [] i j = [(i, [j])]
addEdge ((x, l):q) i j
  | x == i    = (x, insert j l):q
  | otherwise = (x, l) : addEdge q i j

makeGraph :: [(Int, [Int])] -> [(Int, [Int])]
makeGraph [] = []
makeGraph ((x, l):q) =
  let graph  = makeGraph q
      graph' = foldl (`addEdge` x) graph l
  in foldl (\res j -> addEdge res j x) graph' l

neighbours :: [(Int, [Int])] -> Int -> [Int]
neighbours g x = fromMaybe [] (lookup x g)

minList :: [a] -> (a -> a -> Ordering) -> Maybe a
minList [] _ = Nothing
minList (x:q) f =
  case minList q f of
    Nothing -> Just x
    Just y  | f x y == LT -> Just x
            | otherwise   -> Just y

applyMaybe :: Maybe a -> (a -> b) -> Maybe b
applyMaybe Nothing _  = Nothing
applyMaybe (Just x) f = Just (f x)

minTimeAmongNeighbours :: [Int] -> [(Int, Int)] -> Maybe Int
minTimeAmongNeighbours neighbours visited =
  let visitedNeighbours = filter (\(x, _) -> x `elem` neighbours) visited
  in applyMaybe (minList visitedNeighbours (\(_, t1) (_, t2) -> compare t1 t2)) snd

deleteNothings :: [(a, Maybe b, c)] -> [(a, b, c)]
deleteNothings [] = []
deleteNothings ((_, Nothing, _):q) = deleteNothings q
deleteNothings ((x, Just y, z):q) = (x, y, z) : deleteNothings q

fst3 :: (a, b, c) -> a
fst3 (x, _, _) = x

-- graph, visited, vertex, time
findNext :: [(Int, [Int])] -> [(Int, Int)] -> Int -> Int -> Int
findNext graph visited vertex time =
  let potentialNeighbours =
        filter (\x -> all ((x /=) . fst) visited) (neighbours graph vertex)
      neighboursNeighbours =
        map (\x -> (x, neighbours graph x)) potentialNeighbours
      neighboursWithData =
        map (\(x, ns) -> (x, minTimeAmongNeighbours ns visited, length ns)) neighboursNeighbours
      candidates = deleteNothings neighboursWithData
  in maybe vertex fst3 (minList candidates (\(_, i, j) (_, i', j') -> compare (i, j) (i', j')))

-- graph, visited + times, current time, current vertex -> zigzag path
zigzag :: [(Int, [Int])] -> [(Int, Int)] -> Int -> Int -> [Int]
zigzag graph visited time vertex
  | next == vertex = [vertex]
  | otherwise      = vertex : zigzag graph ((next, time+1):visited) (time+1) next
    where next = findNext graph visited vertex time

findCorners :: [(Int, [Int])] -> [Int]
findCorners graph =
  map fst (filter (\(_, l) -> length l == 2) graph)

solvePartOne :: [(Int, [Int])] -> Int
solvePartOne g =
  let corners = findCorners g
      start   = head corners
      path    = zigzag g [(start, 0)] 0 start
      middle  = length path `div` 2
  in path !! middle


--------- PART 2 ----------

nextCoordinates :: (Int, Int) -> Int -> Bool -> ((Int, Int), Bool)
nextCoordinates (i, j) len right
  | j == len-1 && right     = ((i+1, len-1), False)
  | j == 0     && not right = ((i+1, 0), True)
  | right                   = ((i, j+1), right)
  | otherwise               = ((i, j-1), right)


-- zigzag path, coordinates constraints, current coordinates, line length,
-- going to the right, currently known coordinates offset, known 2026
-- coordinates without offset applied
--  -> coordinates offset if the first one is the current coordinates knowing
--     the constraints + coordinates of 2026 without the offset applied
findCoordinatesOffset ::
  [Int] -> [(Int, (Int, Int))] -> (Int, Int) -> Int -> Bool -> Maybe (Int, Int)
  -> Maybe (Int, Int) -> Maybe ((Int, Int), (Int, Int))
findCoordinatesOffset [] _ _ _ _ offset coord2026 =
  case (offset, coord2026) of
    (Just o, Just c) -> Just (o, c)
    _                -> Nothing
findCoordinatesOffset (x:q) constraints (i, j) len right offset coord2026 =
  case (lookup x constraints, offset) of
    (Nothing, _)                 ->
      findCoordinatesOffset q constraints ij len right' offset coord2026'
    (Just (ix, jx), Nothing)     ->
      findCoordinatesOffset q constraints ij len right' (Just (ix-i, jx-j)) coord2026'
    (Just (ix, jx), Just (io, jo))
      | io == ix-i && jo == jx-j ->
        findCoordinatesOffset q constraints ij len right' offset coord2026'
      | otherwise                -> Nothing
  where (ij, right') = nextCoordinates (i, j) len right
        coord2026'   | x == 2026 = Just (i, j)
                     | otherwise = coord2026


solvePartTwo :: [(Int, [Int])] -> (Int, Int)
solvePartTwo g =
  let corners = findCorners g
      paths = map (\start -> zigzag g [(start, 0)] 0 start) corners
      lenline = (round . sqrt . int2Float . length) (head paths)
      constraints = [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))]
      possibleOffsets = mapMaybe (\path -> findCoordinatesOffset path constraints (0, 0) lenline True Nothing Nothing) paths
      ((oi, oj), (i2026, j2026)) = head possibleOffsets
  in (oi+i2026, oj+j2026)


main =
  do input <- fmap (makeGraph . parseInput) (openInput "input")
     print (solvePartOne input)
     print (solvePartTwo input)

