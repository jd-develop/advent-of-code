
openInput :: FilePath -> IO [String]
openInput path =
  fmap words content
  where content = readFile path

isDigit :: Char -> Bool
isDigit x = '0' <= x && x <= '9'

filterMap :: (a -> Maybe b) -> [a] -> [b]
filterMap _ [] = []
filterMap f (x:q) =
  case f x of
    Just y -> y:filterMap f q
    Nothing -> filterMap f q


data Button =
    Num Int
  | Mult Int
  | Div Int
  | AlphaRepl Int Int
  | Oct
  | Backsp

parseButton :: String -> Maybe Button
parseButton "[oct]" = Just Oct
parseButton "[bksp]" = Just Backsp
parseButton ('[':a:b:s)
  | b == ']'   = Just (Num (fromEnum a - 0x30))
  | a == '*'   = Just (Mult (fromEnum b - 0x30))
  | a == '/'   = Just (Div (fromEnum b - 0x30))
  | b == '-'   =
    case s of
      '>':c:"]" -> Just (AlphaRepl (fromEnum a - 0x30) (fromEnum c - 0x30))
      _         -> Nothing
  | otherwise  = Nothing
parseButton _ = Nothing


parseInput :: [String] -> [Button]
parseInput = filterMap parseButton

insert :: Ord a => a -> [a] -> [a]
insert e [] = [e]
insert e (x:q)
  | x < e     = x : insert e q
  | x == e    = x:q
  | otherwise = e:x:q


-- the result is sorted, but the lists inside can be in any order
concatUnique :: Ord a => [[a]] -> [a]
concatUnique [] = []
concatUnique ([]:q) = concatUnique q
concatUnique ((x:q):q') = insert x (concatUnique (q:q'))

replaceDigit :: Int -> Int -> Int -> Int
replaceDigit 0 0 i = i
replaceDigit 0 _ _ = 0
replaceDigit a i j
  | lastDigit == i = j + remaining
  | otherwise      = lastDigit + remaining
    where aRemaining = a `div` 10
          remaining | aRemaining == 0 = 0
                    | otherwise       = 10 * replaceDigit (a `div` 10) i j
          lastDigit = a `mod` 10

octal :: Int -> Int
octal 0 = 0
octal i = (i `mod` 8) + 10 * octal (i `div` 8)

applyButton :: Int -> Button -> Int
applyButton a (Num i)         = a*10 + i
applyButton a (Mult i)        = a * i
applyButton a (Div i)         = a `div` i
applyButton a (AlphaRepl i j) = replaceDigit a i j
applyButton a Oct             = octal a
applyButton a Backsp          = a `div` 10

allButtons :: Int -> [Button] -> [Int]
allButtons 0 [] = []
allButtons 0 (Num i : q) = i : allButtons 0 q
allButtons 0 (AlphaRepl 0 i : q) = i : allButtons 0 q
allButtons 0 (_ : q) = allButtons 0 q
allButtons i buttons = map (applyButton i) buttons

allPossibilities :: Int -> Int -> [Button] -> [Int]
allPossibilities 0 a _ = [a]
allPossibilities i a buttons =
  let possibilitiesBeforeButton = allPossibilities (i-1) a buttons in
  concatUnique (map (`allButtons` buttons) possibilitiesBeforeButton)

solvePartOne :: [Button] -> Int
solvePartOne buttons = sum (allPossibilities 3 0 buttons)


applyButton2 :: Int -> Button -> Int
applyButton2 a b
  | res >= 10000 = a
  | otherwise    = res
    where res = applyButton a b

allButtons2 :: Int -> [Button] -> [Int]
allButtons2 0 [] = []
allButtons2 0 (Num i : q) = i : allButtons 0 q
allButtons2 0 (AlphaRepl 0 i : q) = i : allButtons 0 q
allButtons2 0 (_ : q) = allButtons 0 q
allButtons2 i buttons = map (applyButton2 i) buttons

saturation :: [Int] -> [Button] -> [Int]
saturation l buttons
  | res == l  = l
  | otherwise = saturation res buttons
    where res = concatUnique (map (`allButtons2` buttons) l)

-- this runs in 32 seconds on my machine. Good enough.
solvePartTwo :: [Button] -> Int
solvePartTwo buttons = sum (saturation [0] buttons)

main =
  do input <- fmap parseInput (openInput "input")
     print (solvePartOne input)
     print (solvePartTwo input)

