module Cat.Cat
    (idleTextures,
     hurtTextures,
     walkTextures,
     springBootsTextures,
     speedBootsTextures,
     rainBootsTextures,
     ponchoTextures,
     shieldTextures,
     umbrellaTextures,
     skateboardTextures,
     pogostickTextures,
     fallUmbrellaTextures,
     upsUmbrellaTextures,
     laserTextures,
     Cat(Cat),
     initCat,
     catPos,
     catVelocity,
     catDirection,
     catTexture,
     catItemName,
     catItemDuration,
     catAnimations,
     drawCat,
     catHitbox,
     catPoly,
     updateCatVel,
     updateCatPos,
     updateCatAnim,
     updateCatItemDuration) where

import Nxt.Graphics
import Nxt.Types
import Data.List (nub)
import qualified Data.Map.Strict as Map
import Settings.CatSettings as CatSettings
import Settings.Path

data CatAnimations = CatAnimations
    {
        idleTextures            :: [Nxt.Types.Texture],
        hurtTextures            :: [Nxt.Types.Texture],
        walkTextures            :: [Nxt.Types.Texture],
        springBootsTextures     :: [Nxt.Types.Texture],
        speedBootsTextures      :: [Nxt.Types.Texture],
        rainBootsTextures       :: [Nxt.Types.Texture],
        ponchoTextures          :: [Nxt.Types.Texture],
        shieldTextures          :: [Nxt.Types.Texture],
        umbrellaTextures        :: [Nxt.Types.Texture],
        skateboardTextures      :: [Nxt.Types.Texture],
        pogostickTextures       :: [Nxt.Types.Texture],
        fallUmbrellaTextures    :: [Nxt.Types.Texture],
        upsUmbrellaTextures     :: [Nxt.Types.Texture],
        laserTextures           :: [Nxt.Types.Texture]
    }

data Cat = Cat
    {
        catPos          :: Vector2d,
        catVelocity     :: Vector2d,
        catDirection    :: Direction,
        catTexture      :: [Nxt.Types.Texture],
        catItemName     :: String,
        catItemDuration :: Maybe Int,
        catAnimations   :: CatAnimations
    }

-- initCatAnimations
framePaths :: String -> Int -> [String]
framePaths prefix n = [prefix ++ show i ++ ".png" | i <- [1..n]]

cycleFrom :: Map.Map String Nxt.Types.Texture -> String -> Int -> Int -> [Nxt.Types.Texture]
cycleFrom m prefix frames frameTime =
    let texLists = [m Map.! (prefix ++ show n ++ ".png") | n <- [1..frames]]
    in cycle $ foldr ((++) . replicate frameTime) [] texLists

cycleFrom2 :: Map.Map String Nxt.Types.Texture -> String -> Int -> Int -> Int -> [Nxt.Types.Texture]
cycleFrom2 m prefix frames lastFrame frameTime =
    let texLists = [m Map.! (prefix ++ show n ++ ".png") | n <- [1..frames]]
        texLast = m Map.! (prefix ++ show lastFrame ++ ".png")
    in foldr ((++) . replicate frameTime) (repeat texLast) texLists

repeatFromN :: Map.Map String Nxt.Types.Texture -> String -> Int -> Int -> Int -> Int -> Int -> Int -> [Nxt.Types.Texture]
repeatFromN m filePath frames startRepeat endRepeat nRepeats lastFrame frameTime =
    let lookupTex n = m Map.! (filePath ++ show n ++ ".png")
        texLists = map lookupTex [1..frames]
        repeatTexLists = map lookupTex [startRepeat..endRepeat]
        endTexLists = map lookupTex [(endRepeat + 1)..lastFrame]
    in replicate 60 (last endTexLists)
       ++ foldr ((++) . replicate frameTime) [] texLists
       ++ take (nRepeats * frameTime * (endRepeat - startRepeat)) (cycle $ foldr ((++) . replicate frameTime) [] repeatTexLists)
       ++ foldr ((++) . replicate frameTime) (repeat $ last endTexLists) endTexLists

initCatAnimations :: IO CatAnimations
initCatAnimations = do
    dataPath <- getDataDir
    let idleP = dataPath ++ "/data/cat/cat-idle/cat-idle"
        hurtP = dataPath ++ "/data/cat/cat-hurt/cat-hurt"
        walkP = dataPath ++ "/data/cat/cat-walk/cat-walk"
        springP = dataPath ++ "/data/cat/cat-springboots/cat-springboots"
        speedP = dataPath ++ "/data/cat/cat-speedboots/cat-speedboots"
        rainP = dataPath ++ "/data/cat/cat-rainboots/cat-rainboots"
        ponchoP = dataPath ++ "/data/cat/cat-poncho/cat-poncho"
        shieldP = dataPath ++ "/data/cat/cat-shield/cat-shield"
        umbrellaP = dataPath ++ "/data/cat/cat-umbrella/cat-umbrella"
        skateP = dataPath ++ "/data/cat/cat-skateboard/cat-skateboard"
        pogoP = dataPath ++ "/data/cat/cat-pogostick/cat-pogostick"
        fallUmbP = dataPath ++ "/data/cat/cat-umbrella/cat-fall-umbrella"
        upsUmbP = dataPath ++ "/data/cat/cat-upside-down-umbrella/cat-upside-down-umbrella"
        laserP = dataPath ++ "/data/cat/cat-laser/cat-laser"
        allPaths = nub $ concat
            [ framePaths idleP 1
            , framePaths hurtP 1
            , framePaths walkP 10
            , framePaths springP 4
            , framePaths speedP 10
            , framePaths rainP 10
            , framePaths ponchoP 10
            , framePaths shieldP 10
            , framePaths umbrellaP 10
            , framePaths skateP 4
            , framePaths pogoP 3
            , framePaths fallUmbP 1
            , framePaths upsUmbP 1
            , framePaths laserP 41
            ]
    texs <- loadTextures allPaths
    let m = Map.fromList (zip allPaths texs)

    return (CatAnimations
        (cycleFrom m idleP 1 CatSettings.catWalkFrameTime)
        (cycleFrom m hurtP 1 CatSettings.catWalkFrameTime)
        (cycleFrom m walkP 10 CatSettings.catWalkFrameTime)
        (cycleFrom2 m springP 3 4 CatSettings.catSpringFrameTime)
        (cycleFrom m speedP 10 CatSettings.catSpeedFrameTime)
        (cycleFrom m rainP 10 CatSettings.catRainFrameTime)
        (cycleFrom m ponchoP 10 CatSettings.catPonchoFrameTime)
        (cycleFrom m shieldP 10 CatSettings.catShieldFrameTime)
        (cycleFrom m umbrellaP 10 CatSettings.catUmbrellaFrameTime)
        (cycleFrom m skateP 4 CatSettings.catSkateFrameTime)
        (cycleFrom2 m pogoP 2 3 CatSettings.catPogoFrameTime)
        (cycleFrom m fallUmbP 1 CatSettings.catFallUmbrellaFrameTime)
        (cycleFrom m upsUmbP 1 CatSettings.catFallUmbrellaFrameTime)
        (repeatFromN m laserP 29 30 38 5 41 3))

-- initCat
initCat :: Vector2d -> IO Cat
initCat initPos = do
    animations <- initCatAnimations
    let walkTex = walkTextures animations

    return (Cat initPos (CatSettings.catWalkVelX, 0.0) DirRight walkTex "" Nothing animations)

-- drawCat
drawCat :: Cat -> IO ()
-- the below pattern match is for a very crude hack for the post victory laser screen :(
drawCat (Cat (540.0, 340.0) _ _ catTex _ _ _) =
    Nxt.Graphics.drawTextureFlip 540.0 340.0 (head catTex) 1.0 False
drawCat (Cat (catPosX, catPosY) _ catDir catTex _ _ _) =
    Nxt.Graphics.drawTextureFlip (catPosX - (fromIntegral (textureWidth (head catTex)) / 2)) catPosY (head catTex) 1.0 fliped
    where fliped = case catDir of
                    DirLeft -> True
                    DirRight -> False

-- catHitbox
catHitbox :: Cat -> Nxt.Types.Rect
catHitbox (Cat (catPosX, catPosY) _ catDir _ _ _ _) =
    Nxt.Types.Rect (catPosX + xOffset - (width / 2)) catPosY  width height
    where width = 50.0
          height = 80.0
          xOffset = case catDir of
                         DirRight -> 25.0
                         DirLeft -> -25.0

-- catPoly
catPoly :: Cat -> Nxt.Types.Poly
catPoly (Cat (catPosX, catPosY) _ catDir _ _ _ _) =
    Poly 4 [(catPosX + xOffset - (width / 2), catPosY),
            (catPosX + xOffset + (width / 2), catPosY),
            (catPosX + xOffset + (width / 2), catPosY + height),
            (catPosX + xOffset - (width / 2), catPosY + height)]
    where width = 50.0
          height = 80.0
          xOffset = case catDir of
                         DirRight -> 25.0
                         DirLeft -> -25.0

-- updateCatVel
updateCatVel :: Cat -> Nxt.Types.Vector2d -> Cat
updateCatVel c@(Cat (catPosX, catPosY) _ catDir _ _ _ _) (newVelX, newVelY) =
    c {catPos = (catPosX + newVelX, catPosY + newVelY), catVelocity = (newVelX, newVelY),
       catDirection = newDir}
    where newDir
                | newVelX < 0.0 = DirLeft
                | newVelX > 0.0 = DirRight
                | otherwise = catDir

-- updateCatPos
updateCatPos :: Cat -> Nxt.Types.Vector2d -> Cat
updateCatPos cat pos =
    cat {catPos = pos}

-- updateCatAnim
updateCatAnim :: Cat -> Cat
updateCatAnim cat =
    cat {catTexture = tail (catTexture cat)}

-- updateCatItemDuration
updateCatItemDuration :: Cat -> Cat
updateCatItemDuration c@(Cat _ _ _ _ _ Nothing _) = c
updateCatItemDuration c@(Cat _ _ _ _ _ (Just itemDur) anim) =
    if itemDur <= 0
       then c {catItemDuration = Nothing, catItemName = "NoItem", catTexture = walkTextures anim}
       else c {catItemDuration = Just (itemDur - 1)}

