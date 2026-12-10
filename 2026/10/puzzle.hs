import Data.Set (Set, elemAt, delete, empty, insert)
import Data.Maybe (fromMaybe)

openInput :: FilePath -> IO [String]
openInput path = do
  content <- readFile path
  return (lines content)

filterMap :: (a -> Maybe b) -> [a] -> [b]
filterMap _ [] = []
filterMap f (x:q) =
  case f x of
    Just y -> y:filterMap f q
    Nothing -> filterMap f q

split :: Eq a => a -> [a] -> [[a]]
split _ [] = []
split x (y:q)
  | x == y    = [] : split x q
  | otherwise = case split x q of
                  []    -> [[y]]
                  (a:b) -> (y:a):b

data Case =
  Path |
  Crystal |
  Robot |
  Shelter
    deriving (Eq, Show)

type Region = [[Case]]

type Input = [Region]

caseToChar :: Case -> Char
caseToChar c
  | c == Path    = '.'
  | c == Crystal = '#'
  | c == Robot   = '@'
  | c == Shelter = 'S'

regionToStr :: Region -> String
regionToStr = foldl (\acc l -> acc ++ "\n" ++ map caseToChar l) ""

inputToStr :: Input -> String
inputToStr = foldl (\acc r -> acc ++ "\n\n" ++ regionToStr r) ""

charToCase :: Char -> Case
charToCase c
  | c == '.' = Path
  | c == '#' = Crystal
  | c == '@' = Robot
  | c == 'S' = Shelter

parseInput :: [String] -> Input
parseInput input =
  map (map (map charToCase)) (split [] input)

extractMin :: Eq a => Set a -> [(a, Int)] -> Maybe a
extractMin s d
  | null s    = Nothing
  | otherwise =
    Just (fst (foldl (
      \(acc, mdacc) new ->
        case (lookup new d, mdacc) of
          (Nothing, _) -> (acc, mdacc)
          (Just dnew, Nothing) -> (new, Just dnew)
          (Just dnew, Just dacc) | dnew < dacc -> (new, Just dnew)
                                 | otherwise   -> (acc, mdacc)
    ) (x, lookup x d) s))
      where x = elemAt 0 s

(!?) :: [a] -> Int -> Maybe a
[] !? _ = Nothing
(x:_) !? 0 = Just x
(_:q) !? i = q !? (i-1)

(!?#) :: [[Case]] -> (Int, Int) -> Case
l !?# (i, j) =
  case l !? i of
    Nothing -> Crystal
    Just l' -> fromMaybe Crystal (l' !? j)

findNeighbours :: (Int, Int) -> Region -> [(Int, Int)]
findNeighbours (i, j) reg =
  filter
    (\coord -> reg !?# coord /= Crystal)
    [(i+1, j), (i-1, j), (i, j+1), (i, j-1)]

replace :: Eq a => [(a, b)] -> a -> b -> [(a, b)]
replace [] a b = [(a, b)]
replace ((x, y):q) a b
  | x == a    = (a, y) : q
  | otherwise = (x, y) : replace q a b

updateDistances :: Maybe Int -> [((Int, Int), Int)] -> (Int, Int) -> [((Int, Int), Int)]
updateDistances dParent ds neigh =
    case (dParent, lookup neigh ds) of
      (Nothing, _) -> ds
      (Just dp, Nothing) -> (neigh, dp+1) : ds
      (Just dp, Just dn) | dp + 1 < dn -> (neigh, dp+1) : ds
                         | otherwise   -> ds

-- region, start, to visit, distances
dijkstra :: Region -> Set (Int, Int) -> [((Int, Int), Int)] -> Maybe Int
dijkstra r toVisit d = do
  -- extraire le min
  (x, y) <- extractMin toVisit d
  let newToVisit = delete (x, y) toVisit
      distance = lookup (x, y) d
  if r !?# (x, y) == Shelter then
    distance
  else
      -- trouver les voisins
      let neighbours = findNeighbours (x, y) r
          newd = foldl (updateDistances distance) d neighbours
      in dijkstra r newToVisit newd


findRobots :: Region -> (Int, Int) -> [(Int, Int)]
findRobots [] _ = []
findRobots ([]:q) (i, j) = findRobots q (i+1, 0)
findRobots ((x:q):q') (i, j)
  | x == Robot  = (i, j) : findRobots (q:q') (i, j+1)
  | otherwise   = findRobots (q:q') (i, j+1)

findPaths :: Region -> (Int, Int) -> Set (Int, Int)
findPaths [] _ = empty
findPaths ([]:q) (i, j) = findPaths q (i+1, 0)
findPaths ((x:q):q') (i, j)
  | x `elem` [Path, Shelter, Robot] = insert (i, j) (findPaths (q:q') (i, j+1))
  | otherwise                       = findPaths (q:q') (i, j+1)

solveRegion :: Region -> Int
solveRegion r =
  let robots = findRobots r (0, 0)
      paths = findPaths r (0, 0)
      distances = map (\robot -> dijkstra r paths [(robot, 0)]) robots
  in sum (filterMap id distances)

solvePartOne :: Input -> Int
solvePartOne input = product (map solveRegion input)

solvePartTwo :: Input -> ()
solvePartTwo _ = ()

main =
  do input <- fmap parseInput (openInput "input")
     --print input
     --putStrLn (inputToStr input)
     print (solvePartOne input)
     print (solvePartTwo input)

