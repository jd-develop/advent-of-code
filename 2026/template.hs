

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


parseInput :: [String] -> [String]
--parseInput = filterMap (revStrToInt . reverse)
parseInput x = x


solvePartOne :: [String] -> ()
solvePartOne _ = ()

solvePartTwo :: [String] -> ()
solvePartTwo _ = ()

main =
  do input <- fmap parseInput (openInput "input")
     print (solvePartOne input)
     print (solvePartTwo input)

