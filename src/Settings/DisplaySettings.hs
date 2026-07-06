module Settings.DisplaySettings
    (screenRes,
     screenResWidth,
     screenResHeight,
     refreshMS) where

screenRes :: (Int, Int)
screenRes = (truncate screenResWidth, truncate screenResHeight)

screenResWidth :: Double
screenResWidth = 1024.0

screenResHeight :: Double
screenResHeight = 768.0

refreshMS :: Int
refreshMS = 16
