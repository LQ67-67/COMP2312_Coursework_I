import Data.Char


-- 1
-- vigenère cipher: The key is cleaned once up front, if it ends up empty, the encryption and decryption functions will just clean the text and return it unchanged 
-- otherwise, they will use the cleaned key to encrypt or decrypt the cleaned text
vigenere :: String -> (String -> String, String -> String)
vigenere rawKey = (encryptFunction, decryptFunction)
  where
    cleanedKey = cleanString rawKey

    encryptFunction rawText
      | null cleanedKey = cleanString rawText
      | otherwise = encryptRecursive cleanedKey cleanedKey (cleanString rawText)

    decryptFunction rawText
      | null cleanedKey = cleanString rawText
      | otherwise = decryptRecursive cleanedKey cleanedKey (cleanString rawText)

-- Data.Char's isAlpha/toUpper are unicode-aware and would let non A-Z letters through, which breaks the arithmetic below
isAlphaChar :: Char -> Bool
isAlphaChar c = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')

toUpperChar :: Char -> Char
toUpperChar c
  | c >= 'a' && c <= 'z' = chr (ord c - ord 'a' + ord 'A')
  | otherwise = c

-- delete anything that isnot a letter and uppercase what's left
cleanString :: String -> String
cleanString [] = []
cleanString (c : rest)
  | isAlphaChar c = toUpperChar c : cleanString rest
  | otherwise = cleanString rest

-- when the key runs out we restart it from origKey
encryptRecursive :: String -> String -> String -> String
encryptRecursive _ _ [] = []
encryptRecursive origKey [] text = encryptRecursive origKey origKey text
encryptRecursive origKey (k : ks) (t : ts) =
  encryptedChar : encryptRecursive origKey ks ts
  where
    shiftAmount = ord k - ord 'A'
    plainVal = ord t - ord 'A'
    cipherVal = (plainVal + shiftAmount) `mod` 26
    encryptedChar = chr (cipherVal + ord 'A')

decryptRecursive :: String -> String -> String -> String
decryptRecursive _ _ [] = []
decryptRecursive origKey [] text = decryptRecursive origKey origKey text
decryptRecursive origKey (k : ks) (c : cs) =
  decryptedChar : decryptRecursive origKey ks cs
  where
    shiftAmount = ord k - ord 'A'
    cipherVal = ord c - ord 'A'
    plainVal = (cipherVal - shiftAmount + 26) `mod` 26 -- Add 26 to avoid negative values before mod, cuz Haskell's mod can return negative numbers for negative inputs
    decryptedChar = chr (plainVal + ord 'A')


-- 2
-- given a number of buckets n and a string ct, return a list of n lists, where each inner list contains the frequency counts of letters A-Z in the corresponding bucket of ct. Each inner list is sorted in descending order by frequency, and then alphabetically for letters with the same frequency

frequency :: Int -> String -> [[(Char, Int)]]
frequency n ct
  | n <= 0 = []
  | otherwise = generateBuckets 0
  where
    generateBuckets bucketIndex
      | bucketIndex == n = []
      | otherwise = sortedPairs : generateBuckets (bucketIndex + 1)
      where
      -- pick out chars at positions bucketIndex, bucketIndex+n, and so on
        bucketChars = getCharsForBucket bucketIndex n 0 ct
        countedPairs = countLettersInAlphabet ['A' .. 'Z'] bucketChars
        -- count their frequencies and sort the result
        sortedPairs = sortFrequencyList countedPairs

getCharsForBucket :: Int -> Int -> Int -> String -> String
getCharsForBucket _ _ _ [] = []
getCharsForBucket target n currentIndex (c : rest)
  | currentIndex `mod` n == target =
      c : getCharsForBucket target n (currentIndex + 1) rest
  | otherwise =
      getCharsForBucket target n (currentIndex + 1) rest

countOccurrences :: Char -> String -> Int
countOccurrences _ [] = 0
countOccurrences target (c : rest)
  | c == target = 1 + countOccurrences target rest
  | otherwise = countOccurrences target rest

countLettersInAlphabet :: [Char] -> String -> [(Char, Int)]
countLettersInAlphabet [] _ = []
countLettersInAlphabet (a : alphas) text
  | occurrences > 0 = (a, occurrences) : countLettersInAlphabet alphas text
  | otherwise = countLettersInAlphabet alphas text
  where
    occurrences = countOccurrences a text

-- insertion sort, sorting by frequency descending, then alphabetically ascending
insertSortedFrequency :: (Char, Int) -> [(Char, Int)] -> [(Char, Int)]
insertSortedFrequency newPair [] = [newPair]
insertSortedFrequency newPair@(c1, n1) ((c2, n2) : rest)
  | n1 > n2 = newPair : (c2, n2) : rest
  | n1 == n2 && c1 <= c2 = newPair : (c2, n2) : rest
  | otherwise = (c2, n2) : insertSortedFrequency newPair rest

sortFrequencyList :: [(Char, Int)] -> [(Char, Int)]
sortFrequencyList [] = []
sortFrequencyList (pair : rest) =
  insertSortedFrequency pair (sortFrequencyList rest)


-- 3
renderMaze :: [((Integer, Integer), (Integer, Integer))] -> [String]
renderMaze [] = []
renderMaze paths = [ renderRow y | y <- [0 .. maxY] ]
  where
    maxX = findMaxX paths
    maxY = findMaxY paths
    allPoints = expandAllPaths paths

    renderChar (x, y)
      | isPointOnAnyPath (x, y) allPoints = '#'
      | otherwise = ' '

    renderRow y = [ renderChar (x, y) | x <- [0 .. maxX] ]

-- Expand a segment into every grid point it covers. Only horizontal and vertical segments are supported, any diagonal just collapses to []
expandPath :: ((Integer, Integer), (Integer, Integer)) -> [(Integer, Integer)]
expandPath ((x1, y1), (x2, y2))
  | x1 == x2 = [ (x1, y) | y <- [loY .. hiY] ]
  | y1 == y2 = [ (x, y1) | x <- [loX .. hiX] ]
  | otherwise = []
  where
    loY = min y1 y2
    hiY = max y1 y2
    loX = min x1 x2
    hiX = max x1 x2

expandAllPaths :: [((Integer, Integer), (Integer, Integer))] -> [(Integer, Integer)]
expandAllPaths [] = []
expandAllPaths (p : rest) = expandPath p ++ expandAllPaths rest

isPointOnAnyPath :: (Integer, Integer) -> [(Integer, Integer)] -> Bool
isPointOnAnyPath _ [] = False
isPointOnAnyPath point (p : rest)
  | point == p = True
  | otherwise = isPointOnAnyPath point rest

findMaxX :: [((Integer, Integer), (Integer, Integer))] -> Integer
findMaxX [] = 0
findMaxX [((x1, _), (x2, _))] = max x1 x2
findMaxX (((x1, _), (x2, _)) : rest) = max (max x1 x2) (findMaxX rest)

findMaxY :: [((Integer, Integer), (Integer, Integer))] -> Integer
findMaxY [] = 0
findMaxY [((_, y1), (_, y2))] = max y1 y2
findMaxY (((_, y1), (_, y2)) : rest) = max (max y1 y2) (findMaxY rest)


-- 4
-- two paths are connected if they share at least one point in common. 
-- a path is connected to itself
-- if a path is connected to another path, and that second path is connected to a third path, then the first and third paths are also considered connected
connected :: [((Integer, Integer), (Integer, Integer))] -> Bool
connected [] = True
connected (firstPath : restPaths) =
  null (repeatMergeUntilStable (expandPath firstPath) (expandEachPath restPaths))

expandEachPath :: [((Integer, Integer), (Integer, Integer))] -> [[(Integer, Integer)]]
expandEachPath [] = []
expandEachPath (p : rest) = expandPath p : expandEachPath rest

hasCommonPoint :: [(Integer, Integer)] -> [(Integer, Integer)] -> Bool
hasCommonPoint [] _ = False
hasCommonPoint (p : rest) targetList
  | isPointOnAnyPath p targetList = True
  | otherwise = hasCommonPoint rest targetList

-- scan through the list of lists and merge any that have a point in common with the given list of points
scanAndMergePaths :: [(Integer, Integer)] -> [[(Integer, Integer)]] -> ([(Integer, Integer)], [[(Integer, Integer)]], Bool)
scanAndMergePaths currentPts [] = (currentPts, [], False)
scanAndMergePaths currentPts (pathPts : restPaths)
  | hasCommonPoint pathPts currentPts = (mergedPts, mergedRest, True)
  -- if the current path has no points in common with the currentPts, keep it in the list and continue scanning
  | otherwise = (keptPts, pathPts : keptRest, didMerge)
  where
    (mergedPts, mergedRest, _) = scanAndMergePaths (currentPts ++ pathPts) restPaths
    (keptPts, keptRest, didMerge) = scanAndMergePaths currentPts restPaths

-- keep merging until a full pass makes no progress
repeatMergeUntilStable :: [(Integer, Integer)] -> [[(Integer, Integer)]] -> [[(Integer, Integer)]]
repeatMergeUntilStable currentPts unmergedPaths
  | didMerge = repeatMergeUntilStable updatedPts remainingPaths
  | otherwise = remainingPaths
  where
    (updatedPts, remainingPaths, didMerge) =
      scanAndMergePaths currentPts unmergedPaths


-- 5
-- convert a hexadecimal character to its numeric value, or turn two back
hextonum :: Char -> Int
hextonum c
  | c >= '0' && c <= '9' = ord c - ord '0'
  | c >= 'A' && c <= 'F' = ord c - ord 'A' + 10
  | c >= 'a' && c <= 'f' = ord c - ord 'a' + 10
  | otherwise = error "hextonum: invalid hexadecimal character"

numtohex :: Int -> Char
numtohex n
  | n >= 0 && n <= 9 = chr (ord '0' + n)
  | n >= 10 && n <= 15 = chr (ord 'A' + (n - 10))
  | otherwise = error "numtohex: value out of range 0..15"