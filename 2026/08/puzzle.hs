import GHC.Num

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

parseInput :: [String] -> (String, Int, Int)
parseInput [
    'S':'e':'e':'d':':':' ':s,
    'P':'a':'s':'s':'w':'o':'r':'d':' ':'s':'t':'a':'r':'t':':':' ':st,
    'P':'a':'s':'s':'w':'o':'r':'d':' ':'l':'e':'n':'g':'t':'h':':':' ':len
  ] =
    (s, read st, read len)


-- indexes start at 1
expandSeed :: String -> Int -> Int -> Int -> String
expandSeed (x:q) i start len
  | i >= start+len = x:q
  | otherwise      =
    let firsts = reverse (take i (x:q)) in
    x : expandSeed (q ++ firsts) (i+1) start len

solvePartOne :: (String, Int, Int) -> String
solvePartOne (s, start, len) =
  let expansion = expandSeed s 1 start len in
  take len (drop (start-1) expansion)

-- find n such that (n)(n-1)/2 + len0 < k <= (n)(n+1)/2 + len0
findN :: Integer -> Integer -> Integer -> Integer -> Integer
findN k len0 inf sup
  | sup == inf+1                          = inf
  | ((mid * (mid-1)) `div` 2) + len0 >= k = findN k len0 inf mid
  | otherwise                             = findN k len0 mid sup
    where mid = (sup+inf) `div` 2

-- indexes start at 1
findActualIdx :: Integer -> Integer -> Integer
findActualIdx idx len0
  | idx <= len0 = idx
  | otherwise   =
    let n = findN idx len0 0 idx in
    findActualIdx (2*n - idx + len0 + ((n*(n-1)) `div` 2)) len0

solvePartTwo :: (String, Int, Int) -> String
solvePartTwo (s, start, len) =
  let start' = integerFromInt start
      len'   = integerFromInt len
      len0   = integerFromInt (length s) in
  [s !! integerToInt (findActualIdx i len0 - 1) | i <- [(start'+100000000000000)..(start'+100000000000000+len'-1)]]

main =
  do input <- fmap parseInput (openInput "input")
     print (solvePartOne input)
     print (solvePartTwo input)

