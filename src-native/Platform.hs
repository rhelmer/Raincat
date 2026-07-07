module Platform
    (getWindowSize,
     postRedisplay,
     addTimerCallback,
     initWindow,
     runMainLoop,
     setupInput,
     pollInput,
     clearClickState,
     readTextFile,
     loadingComplete) where

import Graphics.UI.GLUT
import Data.IORef
import Input.InputState as InputState
import Game.GameInput

getWindowSize :: IO (Int, Int)
getWindowSize = do
    Size w h <- get windowSize
    return (fromIntegral w, fromIntegral h)

postRedisplay :: IO ()
postRedisplay = Graphics.UI.GLUT.postRedisplay Nothing

addTimerCallback :: Int -> IO () -> IO ()
addTimerCallback = Graphics.UI.GLUT.addTimerCallback

initWindow :: Int -> Int -> String -> IO ()
initWindow w h title = do
    _ <- getArgsAndInitialize
    initialWindowSize $= Size w h
    initialDisplayMode $= [DoubleBuffered]
    _ <- createWindow title
    return ()

runMainLoop :: IO ()
runMainLoop = mainLoop

setupInput :: IORef InputState.KeysState -> IORef InputState.MousePos -> IO ()
setupInput keysRef mouseRef = do
    keyboardMouseCallback $= Just (gameInput keysRef)
    motionCallback $= Just (gameMotion mouseRef)
    passiveMotionCallback $= Just (gameMotion mouseRef)

readTextFile :: FilePath -> IO String
readTextFile = readFile

loadingComplete :: IO ()
loadingComplete = return ()

pollInput :: IORef InputState.MousePos -> IO ()
pollInput _ = return ()

clearClickState :: IORef InputState.KeysState -> IO ()
clearClickState keysRef = do
    keysState <- readIORef keysRef
    writeIORef keysRef (keysState {InputState.lMouseDown = False, InputState.lMousePrevDown = False})
