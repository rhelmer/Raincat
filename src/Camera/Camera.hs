module Camera.Camera
    (CameraPhase(..),
     cameraIntroActive,
     startCameraIntro,
     updateCamera) where

import Nxt.Types
import Input.InputState as InputState
import Panels.ItemPanel
import Level.Level
import Cat.Cat
import Settings.DisplaySettings
import Settings.WorldSettings as WorldSettings
import Settings.CameraSettings
import Platform.Types (fromGLdouble)

data CameraPhase = CameraIntro Int
                 | CameraFree
    deriving (Eq, Show)

cameraIntroActive :: CameraPhase -> Bool
cameraIntroActive (CameraIntro _) = True
cameraIntroActive CameraFree = False

startCameraIntro :: CameraPhase
startCameraIntro = CameraIntro 0

minCameraX :: Level -> Double
minCameraX lvl =
    -(fromIntegral $ levelWidth lvl :: Double) + fromGLdouble screenResWidth

maxCameraY :: Level -> Double
maxCameraY lvl =
    (fromIntegral $ levelHeight lvl :: Double) - fromGLdouble screenResHeight

clampCamera :: Level -> Vector2d -> Vector2d
clampCamera lvl (x, y) =
    (max (minCameraX lvl) (min 0.0 x),
     max 0.0 (min (maxCameraY lvl) y))

smoothStep :: Double -> Double
smoothStep t =
    let u = max 0.0 (min 1.0 t)
    in u * u * (3 - 2 * u)

catCenter :: Cat -> Vector2d
catCenter c =
    let Rect rx ry rw rh = catHitbox c
    in (rx + rw / 2, ry + rh / 2)

rectCenter :: Rect -> Vector2d
rectCenter (Rect rx ry rw rh) =
    (rx + abs rw / 2, ry + abs rh / 2)

endCenter :: LevelData -> Vector2d
endCenter lvlData = rectCenter (levelEnd lvlData)

cameraForWorldPoint :: Level -> Vector2d -> Vector2d
cameraForWorldPoint lvl (px, py) =
    clampCamera lvl
        (fromGLdouble screenResWidth / 2 - px,
         fromGLdouble screenResHeight / 2 - py)

cameraForCatCenter :: Level -> Vector2d -> Vector2d
cameraForCatCenter lvl center = cameraForWorldPoint lvl center

lerp :: Double -> Double -> Double -> Double
lerp a b t = a + (b - a) * t

lerpPoint :: Double -> Vector2d -> Vector2d -> Vector2d
lerpPoint t (x1, y1) (x2, y2) =
    (lerp x1 x2 t, lerp y1 y2 t)

introCameraPos :: Level -> LevelData -> Cat -> Int -> Vector2d
introCameraPos lvl lvlData c frame =
    let totalFrames = cameraIntroFrames + cameraIntroSettleFrames
        spawnView = cameraForCatCenter lvl (catCenter c)
        starView = cameraForWorldPoint lvl (endCenter lvlData)
    in if frame >= totalFrames
          then spawnView
          else if frame < cameraIntroFrames
                  then let t = smoothStep (fromIntegral frame / fromIntegral cameraIntroFrames)
                       in lerpPoint t spawnView starView
                  else let settleT = smoothStep (fromIntegral (frame - cameraIntroFrames)
                                                   / fromIntegral cameraIntroSettleFrames)
                       in lerpPoint settleT starView spawnView

skipIntroInput :: Int -> KeysState -> Bool
skipIntroInput frame keys =
    frame >= cameraIntroGraceFrames
    && (leftKeyDown keys || rightKeyDown keys || upKeyDown keys || downKeyDown keys
        || spaceKeyDown keys
        || (lMouseDown keys && not (lMousePrevDown keys)))

manualCameraOffset :: Level -> KeysState -> Vector2d -> Vector2d
manualCameraOffset lvl keys (cameraX, cameraY) =
    let cameraX'
          | leftKeyDown keys && cameraX < 0.0 =
            cameraX + WorldSettings.cameraSpeed
          | rightKeyDown keys && cameraX > minCameraX lvl =
            cameraX - WorldSettings.cameraSpeed
          | otherwise = cameraX
        cameraY'
          | upKeyDown keys && cameraY > 0.0 =
            cameraY - WorldSettings.cameraSpeed
          | downKeyDown keys && cameraY < maxCameraY lvl =
            cameraY + WorldSettings.cameraSpeed
          | otherwise = cameraY
    in (cameraX', cameraY')

manualPanning :: KeysState -> Bool
manualPanning keys =
    leftKeyDown keys || rightKeyDown keys || upKeyDown keys || downKeyDown keys

catIsMoving :: Cat -> Bool
catIsMoving c =
    let (vx, vy) = catVelocity c
    in abs vx > cameraMoveThreshold || abs vy > cameraMoveThreshold

followCameraPos :: Level -> Cat -> Vector2d -> Vector2d
followCameraPos lvl c current =
    let target = cameraForCatCenter lvl (catCenter c)
    in ( lerp (fst current) (fst target) cameraFollowLerp
       , lerp (snd current) (snd target) cameraFollowLerp)

updateCamera :: CameraPhase -> Level -> LevelData -> Cat -> GoStopState
             -> KeysState -> Vector2d
             -> (Vector2d, CameraPhase)
updateCamera phase lvl lvlData cat goStop keys current =
    case phase of
        CameraIntro frame ->
            if skipIntroInput frame keys
               then (cameraForCatCenter lvl (catCenter cat), CameraFree)
               else let nextFrame = frame + 1
                        totalFrames = cameraIntroFrames + cameraIntroSettleFrames
                    in if nextFrame >= totalFrames
                          then (cameraForCatCenter lvl (catCenter cat), CameraFree)
                          else (introCameraPos lvl lvlData cat nextFrame, CameraIntro nextFrame)
        CameraFree ->
            if manualPanning keys
               then (clampCamera lvl (manualCameraOffset lvl keys current), CameraFree)
               else case goStop of
                      StopState | catIsMoving cat ->
                          (followCameraPos lvl cat current, CameraFree)
                      _ -> (current, CameraFree)
