import Data.List

openInput :: FilePath -> IO String
openInput = fmap init . readFile

flagToInt :: Char -> Int
flagToInt 'r' = 6
flagToInt 'o' = 1
flagToInt 'y' = 2
flagToInt 'g' = 3
flagToInt 'b' = 4
flagToInt 'v' = 5
flagToInt  _  = 0

calculDistance :: Char -> Char -> Int
calculDistance pos flag
  | d <= 0    = d + 6
  | otherwise = d
    where d = flagToInt flag - flagToInt pos

steps :: (Char, Int) -> Char -> (Char, Int)
steps (pos, acc) flag = (flag, acc + calculDistance pos flag)

solvePartOne :: String -> Int
solvePartOne = snd . foldl steps ('r', 0)

remove :: Eq a => [a] -> a -> [a]
remove [] _ = []
remove (x:q) a
  | x == a    = remove q a
  | otherwise = x:remove q a

-- current flag, current best, distance from current best, occurences of the best, rest of the list
bestChar :: Char -> Char -> Int -> Int -> String -> (Char, Int, Int)
bestChar _ currentBest d count [] = (currentBest, count, d)
bestChar pos currentBest currentBestDistance count (x:q)
  | currentBest == x         = bestChar pos currentBest currentBestDistance (count+1) q
  | d >= currentBestDistance = bestChar pos x d 1 q
  | otherwise                = bestChar pos currentBest currentBestDistance count q
    where d = calculDistance pos x

-- current flag, rest of the program to rearrange
rearrange :: Char -> Int -> String -> Int
rearrange _ acc [] = acc
rearrange pos acc (x:q) =
  rearrange best (acc + d + (c-1)*6) (remove (x:q) best)
  where (best, c, d) = bestChar pos x (calculDistance pos x) 1 q

solvePartTwo :: String -> Int
solvePartTwo = rearrange 'r' 0

main =
  do input <- openInput "input"
     print (solvePartOne input)
     print (solvePartTwo input)

