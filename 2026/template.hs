
openInput :: FilePath -> IO [String]
openInput path =
  fmap lines content
  where content = readFile path


solvePartOne :: [String] -> ()
solvePartOne _ = ()

solvePartTwo :: [String] -> ()
solvePartTwo _ = ()

printLn :: Show a => a -> IO ()
printLn x = do (putStr . show) x
               putStr "\n"

main =
  do fmap printLn res1
     fmap printLn res2
  where input = openInput "input"
        res1 = fmap solvePartOne input
        res2 = fmap solvePartTwo input

