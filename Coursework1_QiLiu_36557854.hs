import Data.Char

-- 1
vigenere :: String -> (String -> String, String -> String)
vigenere rawKey = (encryptFunction, decryptFunction)
  where
    cleanedKey = cleanString rawKey

    encryptFunction rawText
      | null cleanedKey = cleanString rawText
      | otherwise =
          let cleanedText = cleanString rawText
           in encryptRecursive cleanedKey cleanedKey cleanedText

    decryptFunction rawText
      | null cleanedKey = cleanString rawText
      | otherwise =
          let cleanedText = cleanString rawText
           in decryptRecursive cleanedKey cleanedKey cleanedText

cleanString :: String -> String
cleanString [] = []
cleanString (char : restChars)
  | isAlpha char = toUpper char : cleanString restChars
  | otherwise = cleanString restChars

encryptRecursive :: String -> String -> String -> String
encryptRecursive _ _ [] = []
encryptRecursive origKey [] text = encryptRecursive origKey origKey text
encryptRecursive origKey (keyChar : restKey) (textChar : restText) =
  let shiftAmount = ord keyChar - ord 'A'
      plainVal = ord textChar - ord 'A'
      cipherVal = (plainVal + shiftAmount) `mod` 26
      encryptedChar = chr (cipherVal + ord 'A')
   in encryptedChar : encryptRecursive origKey restKey restText

decryptRecursive :: String -> String -> String -> String
decryptRecursive _ _ [] = []
decryptRecursive origKey [] text = decryptRecursive origKey origKey text
decryptRecursive origKey (keyChar : restKey) (cipherChar : restText) =
  let shiftAmount = ord keyChar - ord 'A'
      cipherVal = ord cipherChar - ord 'A'
      plainVal = (cipherVal - shiftAmount + 26) `mod` 26
      decryptedChar = chr (plainVal + ord 'A')
   in decryptedChar : decryptRecursive origKey restKey restText

-- 2
frequency :: Int -> String -> [[(Char, Int)]]
frequency n ct
  | n <= 0 = []
  | otherwise = generateBuckets 0
  where
    generateBuckets bucketIndex
      | bucketIndex == n = []
      | otherwise =
          let bucketChars = getCharsForBucket bucketIndex n 0 ct
              countedPairs = countLettersInAlphabet ['A' .. 'Z'] bucketChars
              sortedPairs = sortFrequencyList countedPairs
           in sortedPairs : generateBuckets (bucketIndex + 1)

getCharsForBucket :: Int -> Int -> Int -> String -> String
getCharsForBucket _ _ _ [] = []
getCharsForBucket target n currentIndex (char : restChars)
  | currentIndex `mod` n == target =
      char : getCharsForBucket target n (currentIndex + 1) restChars
  | otherwise =
      getCharsForBucket target n (currentIndex + 1) restChars

countOccurrences :: Char -> String -> Int
countOccurrences _ [] = 0
countOccurrences target (char : restChars)
  | char == target = 1 + countOccurrences target restChars
  | otherwise = countOccurrences target restChars

countLettersInAlphabet :: [Char] -> String -> [(Char, Int)]
countLettersInAlphabet [] _ = []
countLettersInAlphabet (alpha : restAlpha) text =
  let occurrences = countOccurrences alpha text
   in if occurrences > 0
        then (alpha, occurrences) : countLettersInAlphabet restAlpha text
        else countLettersInAlphabet restAlpha text

insertSortedFrequency :: (Char, Int) -> [(Char, Int)] -> [(Char, Int)]
insertSortedFrequency newPair [] = [newPair]
insertSortedFrequency (c1, cnt1) ((c2, cnt2) : rest)
  | cnt1 > cnt2 = (c1, cnt1) : (c2, cnt2) : rest
  | cnt1 < cnt2 = (c2, cnt2) : insertSortedFrequency (c1, cnt1) rest
  | otherwise =
      if c1 <= c2
        then (c1, cnt1) : (c2, cnt2) : rest
        else (c2, cnt2) : insertSortedFrequency (c1, cnt1) rest

sortFrequencyList :: [(Char, Int)] -> [(Char, Int)]
sortFrequencyList [] = []
sortFrequencyList (pair : restPairs) =
  insertSortedFrequency pair (sortFrequencyList restPairs)

-- 3
renderMaze :: [((Integer, Integer), (Integer, Integer))] -> [String]
renderMaze [] = []
renderMaze paths =
  let maxX = findMaxX paths
      maxY = findMaxY paths
      allPoints = expandAllPaths paths

      renderChar (x, y) =
        if isPointOnAnyPath (x, y) allPoints
          then '#'
          else ' '

      renderRow y = [renderChar (x, y) | x <- [0 .. maxX]]
   in [renderRow y | y <- [0 .. maxY]]

expandPath :: ((Integer, Integer), (Integer, Integer)) -> [(Integer, Integer)]
expandPath ((x1, y1), (x2, y2))
  | x1 == x2 =
      let startY = min y1 y2
          endY = max y1 y2
       in [(x1, y) | y <- [startY .. endY]]
  | y1 == y2 =
      let startX = min x1 x2
          endX = max x1 x2
       in [(x, y1) | x <- [startX .. endX]]
  | otherwise = []

expandAllPaths :: [((Integer, Integer), (Integer, Integer))] -> [(Integer, Integer)]
expandAllPaths [] = []
expandAllPaths (path : restPaths) = expandPath path ++ expandAllPaths restPaths

isPointOnAnyPath :: (Integer, Integer) -> [(Integer, Integer)] -> Bool
isPointOnAnyPath _ [] = False
isPointOnAnyPath point (p : restPoints)
  | point == p = True
  | otherwise = isPointOnAnyPath point restPoints

findMaxX :: [((Integer, Integer), (Integer, Integer))] -> Integer
findMaxX [] = 0
findMaxX [((x1, _), (x2, _))] = max x1 x2
findMaxX (((x1, _), (x2, _)) : rest) = max (max x1 x2) (findMaxX rest)

findMaxY :: [((Integer, Integer), (Integer, Integer))] -> Integer
findMaxY [] = 0
findMaxY [((_, y1), (_, y2))] = max y1 y2
findMaxY (((_, y1), (_, y2)) : rest) = max (max y1 y2) (findMaxY rest)

-- 4
connected :: [((Integer, Integer), (Integer, Integer))] -> Bool
connected [] = True
connected paths =
  case expandEachPath paths of
    [] -> True
    (firstPathPoints : otherPaths) ->
      let unmergedPaths = repeatMergeUntilStable firstPathPoints otherPaths
       in null unmergedPaths

expandEachPath :: [((Integer, Integer), (Integer, Integer))] -> [[(Integer, Integer)]]
expandEachPath [] = []
expandEachPath (path : restPaths) = expandPath path : expandEachPath restPaths

hasCommonPoint :: [(Integer, Integer)] -> [(Integer, Integer)] -> Bool
hasCommonPoint [] _ = False
hasCommonPoint (pt : restPts) targetList
  | isPointOnAnyPath pt targetList = True
  | otherwise = hasCommonPoint restPts targetList

scanAndMergePaths :: [(Integer, Integer)] -> [[(Integer, Integer)]] -> ([(Integer, Integer)], [[(Integer, Integer)]], Bool)
scanAndMergePaths currentPts [] = (currentPts, [], False)
scanAndMergePaths currentPts (pathPts : restPaths)
  | hasCommonPoint pathPts currentPts =
      let (finalPts, finalRest, _) =
            scanAndMergePaths (currentPts ++ pathPts) restPaths
       in (finalPts, finalRest, True)
  | otherwise =
      let (finalPts, finalRest, didMerge) =
            scanAndMergePaths currentPts restPaths
       in (finalPts, pathPts : finalRest, didMerge)

repeatMergeUntilStable :: [(Integer, Integer)] -> [[(Integer, Integer)]] -> [[(Integer, Integer)]]
repeatMergeUntilStable currentPts unmergedPaths =
  let (updatedPts, remainingPaths, didMerge) =
        scanAndMergePaths currentPts unmergedPaths
   in if didMerge
        then repeatMergeUntilStable updatedPts remainingPaths
        else remainingPaths

-- 5
hextonum :: Char -> Int
hextonum char
  | char >= '0' && char <= '9' = ord char - ord '0'
  | char >= 'A' && char <= 'F' = ord char - ord 'A' + 10
  | char >= 'a' && char <= 'f' = ord char - ord 'a' + 10
  | otherwise = error "hextonum: invalid hexadecimal character"

numtohex :: Int -> Char
numtohex num
  | num >= 0 && num <= 9 = chr (ord '0' + num)
  | num >= 10 && num <= 15 = chr (ord 'A' + (num - 10))
  | otherwise = error "numtohex: value out of range 0..15"