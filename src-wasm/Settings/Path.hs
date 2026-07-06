module Settings.Path
    (getDataDir) where

getDataDir :: IO FilePath
getDataDir = return "."
