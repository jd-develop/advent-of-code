import Data.List

openInput :: FilePath -> IO [String]
openInput path =
  fmap lines content
  where content = readFile path

parseInput :: [String] -> [Int]
parseInput = map read

add1 :: Eq a => [(a, Int)] -> a -> [(a, Int)]
add1 [] e = [(e, 1)]
add1 ((x, i):q) e
  | e == x    = (x, i+1):q
  | otherwise = (x, i):add1 q e

countElements :: Eq a => [a] -> [(a, Int)]
countElements = foldl add1 []

multiply3Firsts :: [(Int, b)] -> Int
multiply3Firsts ((a, _):(b, _):(c, _):_) = a * b * c
multiply3Firsts _ = 1

solve :: ((Int, Int) -> (Int, Int) -> Ordering) -> [Int] -> Int
solve f l =
  let counted = countElements l in
  let sorted = sortBy f counted in
  multiply3Firsts sorted

solvePartOne :: [Int] -> Int
solvePartOne = solve (\(_, i) (_, j) -> compare j i)

solvePartTwo :: [Int] -> Int
solvePartTwo = solve (\(_, i) (_, j) -> compare i j)

main =
  do input <- fmap parseInput (openInput "input")
     print (solvePartOne input)
     print (solvePartTwo input)

