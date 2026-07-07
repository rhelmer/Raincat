module Settings.CameraSettings
    (cameraIntroFrames,
     cameraIntroSettleFrames,
     cameraIntroGraceFrames,
     cameraFollowLerp,
     cameraMoveThreshold) where

cameraIntroFrames :: Int
cameraIntroFrames = 120

cameraIntroSettleFrames :: Int
cameraIntroSettleFrames = 30

-- Ignore skip input briefly so the level-select click does not cancel the pan.
cameraIntroGraceFrames :: Int
cameraIntroGraceFrames = 30

cameraFollowLerp :: Double
cameraFollowLerp = 0.12

cameraMoveThreshold :: Double
cameraMoveThreshold = 0.05
