module Level.Level
    (Level(Level),
     LevelData(LevelData),
     levelData,
     levelWidth,
     levelHeight,
     levelItemCounts,
     levelEnd,
     levelCat,
     levelFireHydrantsL,
     levelFireHydrantsR,
     levelPuddles,
     levelRects,
     levelPolys,
     levelBackgrounds,
     openLevel) where

import Nxt.Types
import qualified Control.Exception as CE
import qualified Error.Error as E
import Settings.DisplaySettings
import Platform.Types
import Platform (readTextFile)
import Control.Arrow (second)

data LevelData = LevelData
        {
        levelEnd            :: Rect,
        levelCat            :: Rect,
        levelFireHydrantsL  :: [Rect],
        levelFireHydrantsR  :: [Rect],
        levelPuddles        :: [Rect],
        levelRects          :: [Rect],
        levelPolys          :: [Poly],
        levelBackgrounds    :: [(Vector2d, Nxt.Types.Texture)]
        }
data Level = Level
        {
        levelWidth      :: Int,
        levelHeight     :: Int,
        levelItemCounts :: [Int],
        levelData       :: LevelData
        }

-- readInt
readInt' :: String -> Int
readInt' = read

-- readDouble
readDouble' :: String -> Double
readDouble' = read

-- openLevel
openLevel :: String -> IO Level
openLevel file = do
    contents <- readTextFile file
    let lines' = lines contents
    return (parseLevelLines lines')

-- parseLevel
parseLevelLines :: [String] -> Level
parseLevelLines (levelDimensionS:itemCountsS:numObjectS:shapeLines) =
    let levelDimension = map readInt' (words levelDimensionS)
        itemCountsList = map readInt' (words itemCountsS)
        --itemCounts = initItemCount itemCountsList
        numObject = readInt' numObjectS
        dummyData = LevelData (Rect 0 0 0 0) (Rect 0 0 0 0) [] [] [] [] [] []
        levelDataT = transformCoord (parseShapeLines numObject shapeLines dummyData)
    in Level (head levelDimension) (last levelDimension) itemCountsList levelDataT
parseLevelLines _ = CE.throw (E.BadLevelData "incomplete level file")

-- parseShape
parseShapeLines :: Int -> [String] -> LevelData -> LevelData
parseShapeLines 0 _ leveldata = leveldata
parseShapeLines _ [] leveldata = leveldata
parseShapeLines numShapes (coordS:rest) (leveldata@(LevelData _ _ fireHydrantsL fireHydrantsR puddles rects polys _)) =
    let toks = words coordS
        coord = map readDouble' (tail toks)
        verts = parseVerts coord
        poly = Poly (length verts) verts
        obj = head toks
        newLevelData = case obj of
                         "rectangle"        -> leveldata {levelRects = parseRect coord : rects}
                         "cat"              -> leveldata {levelCat = parseRect coord}
                         "end"              -> leveldata {levelEnd = parseRect coord}
                         "firehydrantLeft"  -> leveldata {levelFireHydrantsL = parseRect coord : fireHydrantsL}
                         "firehydrantRight" -> leveldata {levelFireHydrantsR = parseRect coord : fireHydrantsR}
                         "puddle"           -> leveldata {levelPuddles = parseRect coord : puddles}
                         "polygon"          -> leveldata {levelPolys = poly : polys}
                         _                  -> CE.throw (E.BadLevelData obj)
    in parseShapeLines (numShapes - 1) rest newLevelData

-- transform coordinates from using top left as (0,0) to bottom left as (0,0)
transformCoord :: LevelData -> LevelData
transformCoord (LevelData end cat fireHydrantsL fireHydrantsR puddles rects polys bgTex) =
    LevelData (transformR end) (transformR cat) (map transformR fireHydrantsL) (map transformR fireHydrantsR) (map transformR puddles) (map transformR rects) (map transformP polys) bgTex
    where transformR (Rect rx ry rw rh) = let sh' = fromGLdouble screenResHeight
                                          in Rect rx (sh' - ry) rw (-rh)
          transformP (Poly polyS polyVs) = let sh' = fromGLdouble screenResHeight
                                           in Poly polyS (map (second (sh' -)) polyVs)

-- parseVerts
parseVerts :: [Double] -> [Vector2d]
parseVerts [] = []
parseVerts (_x:[]) = CE.throw E.BadVerticesData
parseVerts (x:y:vs) = (x,y):parseVerts vs

-- parseRect
parseRect :: [Double] -> Rect
parseRect coords =
    if length coords /= 8
    then CE.throw E.BadRectData
    else Rect bottomLX bottomLY width height
        where bottomLX = head coords
              bottomLY = coords !! 1
              width = (coords !! 2) - bottomLX
              height = (coords !! 7) - bottomLY

