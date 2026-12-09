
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


data Trace =
  Obstruction |
  Damaged |
  Vertical |
  Horizontal |
  F |
  Seven |
  L |
  J

instance Show Trace where
  show t = case t of
    Obstruction -> "#"
    Damaged     -> "."
    Vertical    -> "|"
    Horizontal  -> "-"
    F           -> "F"
    Seven       -> "7"
    L           -> "L"
    J           -> "J"

rowToTrace :: String -> [Trace]
rowToTrace [] = []
rowToTrace (c:q)
  | c == '#' = Obstruction : rowToTrace q
  | c == '.' = Damaged     : rowToTrace q
  | c == '|' = Vertical    : rowToTrace q
  | c == '-' = Horizontal  : rowToTrace q
  | c == 'F' = F           : rowToTrace q
  | c == '7' = Seven       : rowToTrace q
  | c == 'L' = L           : rowToTrace q
  | c == 'J' = J           : rowToTrace q

parseInput :: [String] -> [[Trace]]
parseInput x = filter (not . null) (map rowToTrace x)

printingTimeTrace :: Trace -> Int
printingTimeTrace x = case x of
  Obstruction -> 0
  Damaged     -> 0
  Vertical    -> 2
  Horizontal  -> 3
  F           -> 5
  Seven       -> 7
  L           -> 11
  J           -> 13

printingTimeTraceAcc :: (Int, Int, Int) -> Trace -> (Int, Int, Int)
printingTimeTraceAcc (acc, idxl, idxt) x =
  (acc + printingTimeTrace x * (1 + idxl + idxt), idxl, idxt+1000)

-- line, idx of line, idx of trace in line
printingTimeLine :: (Int, Int) -> [Trace] -> (Int, Int)
printingTimeLine (acc, idxl) l =
  let (acc', _, _) = foldl printingTimeTraceAcc (acc, idxl, 0) l in
  (acc', idxl+1)

printingTime :: [[Trace]] -> Int
printingTime l = fst (foldl printingTimeLine (0, 0) l)

solvePartOne :: [[Trace]] -> Int
solvePartOne _ = 0

solvePartTwo :: [[Trace]] -> ()
solvePartTwo _ = ()

main =
  do input <- fmap parseInput (openInput "example3.score.input")
     print input
     print (printingTime input)
     print (solvePartOne input)
     print (solvePartTwo input)

