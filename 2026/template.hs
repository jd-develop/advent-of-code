

openInput :: FilePath -> IO [String]
openInput path =
  fmap lines content
  where content = readFile path

revStrToInt :: String -> Maybe Int
revStrToInt [] = Just 0
revStrToInt (x:q)
  | '0' <= x && x <= '9' =
    case revStrToInt q of
      Just i -> Just (10*i + (fromEnum x - 0x30))
      Nothing -> Nothing
  | otherwise = Nothing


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

