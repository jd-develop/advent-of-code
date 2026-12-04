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

-- string, remaining of the pattern, reversed start of the pattern
matchPattern :: String -> String -> String -> Bool
matchPattern [] r p = True
matchPattern s [] p = matchPattern s (reverse p) []
matchPattern (x:q) (x':q') p
  | x == x'   = matchPattern q q' (x':p)
  | x' == '?' = matchPattern q q' (x:p)
  | x == '?'  = matchPattern q q' (x':p)
  | otherwise = False

minInstrBarcode :: Int -> String -> Int
minInstrBarcode i s
  | matched   = i
  | otherwise = minInstrBarcode (i+1) s
    where matched = matchPattern s (replicate i '?') []

solvePartOne :: [String] -> Int
solvePartOne l = sum (map (minInstrBarcode 1) l)

-- I tought I would have to recode everything becase my solution wouln’t be
-- optimal, but thankfully I was wrong!
solvePartTwo :: [String] -> Int
solvePartTwo l = minInstrBarcode 1 (concat l)

main =
  do input <- openInput "input"
     print (solvePartOne input)
     print (solvePartTwo input)

