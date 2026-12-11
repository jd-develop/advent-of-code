import Data.List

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

data Stmt =
  Add Integer |
  AddToOpposite Integer |
  IfGT Stmt Integer |
  IfLT Stmt Integer

parseIf :: [String] -> Stmt -> Stmt
parseIf ["if", "acc", ">", i] s = IfGT s (read i)
parseIf ["if", "acc", "<", i] s = IfLT s (read i)
parseIf _ s = s

lineToStmt :: [String] -> Maybe Stmt
lineToStmt ("acc":"=":"acc":"+":i:q) = Just (parseIf q (Add (read i)))
lineToStmt ("acc":"=":i:"+":"acc":q) = Just (parseIf q (Add (read i)))
lineToStmt ("acc":"=":"acc":"-":i:q) = Just (parseIf q (Add (negate (read i))))
lineToStmt ("acc":"=":i:"-":"acc":q) = Just (parseIf q (AddToOpposite (read i)))
lineToStmt _ = Nothing

parseInput :: [String] -> [Stmt]
parseInput = filterMap (lineToStmt . words)

runStatement :: Integer -> Stmt -> Integer
runStatement acc (Add i) = acc+i
runStatement acc (AddToOpposite i) = i-acc
runStatement acc (IfGT s i)
  | acc > i   = runStatement acc s
  | otherwise = acc
runStatement acc (IfLT s i)
  | acc < i   = runStatement acc s
  | otherwise = acc

solvePartOne :: [Stmt] -> Integer
solvePartOne = Prelude.foldl runStatement 2026

(-.) :: (Integer, Integer) -> Integer -> (Integer, Integer)
(a, b) -. c = (a-c, b-c)

(.-) :: Integer -> (Integer, Integer) -> (Integer, Integer)
a .- (b, c) = (a - c, a - b)

cutRangeGT :: Integer -> (Integer, Integer) -> Maybe (Integer, Integer)
cutRangeGT i (a, b)
  | a > i     = Just (a, b)
  | b > i     = Just (i+1, b)
  | otherwise = Nothing

cutRangeLT :: Integer -> (Integer, Integer) -> Maybe (Integer, Integer)
cutRangeLT i (a, b)
  | b < i     = Just (a, b)
  | a < i     = Just (a, i-1)
  | otherwise = Nothing

-- we suppose that a <= c
merge :: (Integer, Integer) -> (Integer, Integer) -> Maybe (Integer, Integer)
merge (a, b) (c, d)
  | b >= c-1  = Just (a, d)
  | otherwise = Nothing

mergesSorted :: [(Integer, Integer)] -> [(Integer, Integer)]
mergesSorted [] = []
mergesSorted [x] = [x]
mergesSorted (x:y:q) =
  case merge x y of
    Just new -> mergesSorted (new:q)
    Nothing  -> x : mergesSorted (y:q)

merges :: [(Integer, Integer)] -> [(Integer, Integer)]
merges l = mergesSorted (sort l)

solutionsRange :: [(Integer, Integer)] -> Stmt -> [(Integer, Integer)]
solutionsRange [] _ = []
solutionsRange l (Add i) = map (-. i) l
solutionsRange l (AddToOpposite i) = map (i .-) l
solutionsRange l (IfGT s i) =
  let before = solutionsRange l s
      possible = filterMap (cutRangeGT i) before
      others = filterMap (cutRangeLT (i+1)) l
  in merges (possible ++ others)
solutionsRange l (IfLT s i) =
  let before = solutionsRange l s
      possible = filterMap (cutRangeLT i) before
      others = filterMap (cutRangeGT (i-1)) l
  in merges (possible ++ others)

solvePartTwo :: [Stmt] -> Integer
solvePartTwo s =
  sum (map (\(i, j) -> j-i+1) (foldl solutionsRange [(2026, 2026)] (reverse s)))

main =
  do input <- fmap parseInput (openInput "input")
     print (solvePartOne input)
     print (solvePartTwo input)

