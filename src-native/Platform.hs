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
     loadingComplete,
     getDisplayScale) where

import qualified Graphics.UI.GLUT as GLUT
import Data.IORef
import Input.InputState as InputState
import Game.GameInput

getWindowSize :: IO (Int, Int)
getWindowSize = do
    GLUT.Size w h <- GLUT.get GLUT.windowSize
    return (fromIntegral w, fromIntegral h)

postRedisplay :: IO ()
postRedisplay = GLUT.postRedisplay Nothing

addTimerCallback :: Int -> IO () -> IO ()
addTimerCallback = GLUT.addTimerCallback

initWindow :: Int -> Int -> String -> IO ()
initWindow w h title = do
    _ <- GLUT.getArgsAndInitialize
    GLUT.initialWindowSize GLUT.$= GLUT.Size (fromIntegral w) (fromIntegral h)
    GLUT.initialDisplayMode GLUT.$= [GLUT.DoubleBuffered]
    _ <- GLUT.createWindow title
    return ()

runMainLoop :: IO ()
runMainLoop = GLUT.mainLoop

setupInput :: IORef InputState.KeysState -> IORef InputState.MousePos -> IO ()
setupInput keysRef mouseRef = do
    GLUT.keyboardMouseCallback GLUT.$= Just (gameInput keysRef)
    GLUT.motionCallback GLUT.$= Just (gameMotion mouseRef)
    GLUT.passiveMotionCallback GLUT.$= Just (gameMotion mouseRef)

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

getDisplayScale :: IO Double
getDisplayScale = return 1.0
