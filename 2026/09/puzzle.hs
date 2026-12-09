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


data Trace =
  Obstruction |
  Damaged |
  Vertical |
  Horizontal |
  F |
  Seven |
  L |
  J
    deriving Eq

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

printTraceList :: [Trace] -> String
printTraceList l = concatMap show l ++ "\n"

printTraceListList :: [[Trace]] -> String
printTraceListList = concatMap printTraceList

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

(!?) :: [a] -> Int -> Maybe a
[] !? _ = Nothing
(x:_) !? 0 = Just x
(_:q) !? i = q !? (i-1)

(!?#) :: [[Trace]] -> (Int, Int) -> Trace
l !?# (i, j) =
  case l !? i of
    Nothing -> Obstruction
    Just l' -> fromMaybe Obstruction (l' !? j)

change :: [a] -> Int -> a -> [a]
change [] _ _ = []
change (_:q) 0 t = t:q
change (x:q) i t = x : change q (i-1) t

(!->) :: ([[a]], (Int, Int)) -> a -> [[a]]
([], _) !-> _ = []
(l:q, (0, j)) !-> t = change l j t : q
(l:q, (i, j)) !-> t = l : ((q, (i-1, j)) !-> t)

-- can’t connect = something is physically preventing it
cantConnectToUp :: Trace -> Bool
cantConnectToUp = flip elem [Obstruction, L, J, Horizontal]

cantConnectToDown :: Trace -> Bool
cantConnectToDown = flip elem [Obstruction, Seven, F, Horizontal]

cantConnectToRight :: Trace -> Bool
cantConnectToRight = flip elem [Obstruction, F, L, Vertical]

cantConnectToLeft :: Trace -> Bool
cantConnectToLeft = flip elem [Obstruction, J, Seven, Vertical]

-- can connect = there is something to connect to
canConnectToLeft :: Trace -> Bool
canConnectToLeft = flip elem [Horizontal, L, F]

canConnectToRight :: Trace -> Bool
canConnectToRight = flip elem [Horizontal, J, Seven]

canConnectToUp :: Trace -> Bool
canConnectToUp = flip elem [Vertical, Seven, F]

canConnectToDown :: Trace -> Bool
canConnectToDown = flip elem [Vertical, L, J]

putF :: (Trace, Trace, Trace, Trace) -> Bool
putF (up, down, left, right) =
  let wantsToConnectDown = canConnectToDown down
      wantsToConnectRight = canConnectToRight right
      isOccupiedLeft = cantConnectToLeft left
      isOccupiedUp = cantConnectToUp up in
  (wantsToConnectDown && wantsToConnectRight) || (isOccupiedLeft && isOccupiedUp)

put7 :: (Trace, Trace, Trace, Trace) -> Bool
put7 (up, down, left, right) =
  let wantsToConnectDown = canConnectToDown down
      wantsToConnectLeft = canConnectToLeft left
      isOccupiedRight = cantConnectToRight right
      isOccupiedUp = cantConnectToUp up in
  (wantsToConnectDown && wantsToConnectLeft) || (isOccupiedRight && isOccupiedUp)

putL :: (Trace, Trace, Trace, Trace) -> Bool
putL (up, down, left, right) =
  let wantsToConnectUp = canConnectToUp up
      wantsToConnectRight = canConnectToRight right
      isOccupiedLeft = cantConnectToLeft left
      isOccupiedDown = cantConnectToDown down in
  (wantsToConnectRight && wantsToConnectUp) || (isOccupiedDown && isOccupiedLeft)

putJ :: (Trace, Trace, Trace, Trace) -> Bool
putJ (up, down, left, right) =
  let wantsToConnectUp = canConnectToUp up
      wantsToConnectLeft = canConnectToLeft left
      isOccupiedRight = cantConnectToRight right
      isOccupiedDown = cantConnectToDown down in
  (wantsToConnectLeft && wantsToConnectUp) || (isOccupiedDown && isOccupiedRight)

putVertical :: (Trace, Trace, Trace, Trace) -> Bool
putVertical (up, down, left, right) =
  let wantsToConnectUp = canConnectToUp up
      wantsToConnectDown = canConnectToDown down
      isOccupiedLeft = cantConnectToLeft left
      isOccupiedRight = cantConnectToRight right
  in (wantsToConnectUp && wantsToConnectDown) || (isOccupiedLeft && isOccupiedRight)


putHorizontal :: (Trace, Trace, Trace, Trace) -> Bool
putHorizontal (up, down, left, right) =
  let wantsToConnectLeft = canConnectToLeft left
      wantsToConnectRight = canConnectToRight right
      isOccupiedUp = cantConnectToUp up
      isOccupiedDown = cantConnectToDown down
  in (wantsToConnectLeft && wantsToConnectRight) || (isOccupiedDown && isOccupiedUp)

-- m lines and n columns
oneIteration :: [[Trace]] -> Int -> Int -> Int -> Int -> [[Trace]]
oneIteration l i j m n
  | j == n && i == m-1      = l
  | j == n                  = oneIteration l (i+1) 0 m n
  | l !?# (i, j) /= Damaged = oneIteration l i (j+1) m n
  | putF pos                = oneIteration ((l, (i, j)) !-> F) i (j+1) m n
  | put7 pos                = oneIteration ((l, (i, j)) !-> Seven) i (j+1) m n
  | putL pos                = oneIteration ((l, (i, j)) !-> L) i (j+1) m n
  | putJ pos                = oneIteration ((l, (i, j)) !-> J) i (j+1) m n
  | putVertical pos         = oneIteration ((l, (i, j)) !-> Vertical) i (j+1) m n
  | putHorizontal pos       = oneIteration ((l, (i, j)) !-> Horizontal) i (j+1) m n
  | otherwise               = oneIteration l i (j+1) m n
    where up        = l !?# (i-1, j)
          down      = l !?# (i+1, j)
          left      = l !?# (i, j-1)
          right     = l !?# (i, j+1)
          pos      = (up, down, left, right)

-- m lines and n columns
saturation :: [[Trace]] -> Int -> Int -> [[Trace]]
saturation l m n
  | nextStep == l = l
  | otherwise     = saturation nextStep m n
    where nextStep = oneIteration l 0 0 m n

solvePartOne :: [[Trace]] -> Int
solvePartOne l =
  let m = length l
      n = length (head l) in
  printingTime (saturation l m n)

solvePartTwo :: [[Trace]] -> ()
solvePartTwo _ = ()

main =
  do input <- fmap parseInput (openInput "input")
     print (solvePartOne input)
     print (solvePartTwo input)

