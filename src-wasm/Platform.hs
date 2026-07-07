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

import Data.IORef
import Input.InputState as InputState
import Game.GameInput
import Settings.DisplaySettings as DisplaySettings
import GHC.Wasm.Prim (fromJSString)
import qualified Nxt.JsFFI as JS

getWindowSize :: IO (Int, Int)
getWindowSize = return screenRes

postRedisplay :: IO ()
postRedisplay = return ()

addTimerCallback :: Int -> IO () -> IO ()
addTimerCallback _ _ = return ()
-- Game states call this on desktop (GLUT) for frame pacing; the WASM main loop
-- in Main.hs drives updates via requestAnimationFrame instead.

initWindow :: Int -> Int -> String -> IO ()
initWindow w h _ = JS.setCanvasSize w h

runMainLoop :: IO ()
runMainLoop = return ()

setupInput :: IORef InputState.KeysState -> IORef InputState.MousePos -> IO ()
setupInput keysRef mouseRef = do
    keyCb <- JS.jsFuncFromHs2 (\key down ->
        gameInputKey keysRef (fromJSString (JS.valAsString key)) (JS.valAsInt down /= 0))
    mouseCb <- JS.jsFuncFromHs4 (\x y btn down -> do
        gameMotion mouseRef (JS.valAsInt x) (JS.valAsInt y)
        when (JS.valAsInt btn >= 0) $
            gameInputMouseButton keysRef (JS.valAsInt btn) (JS.valAsInt down /= 0))
    JS.bindInput keyCb mouseCb

pollInput :: IORef InputState.MousePos -> IO ()
pollInput mouseRef = do
    pos <- JS.getMousePos
    x <- JS.valAsInt <$> JS.getProperty (JS.jsString "x") pos
    y <- JS.valAsInt <$> JS.getProperty (JS.jsString "y") pos
    gameMotion mouseRef x y

clearClickState :: IORef InputState.KeysState -> IO ()
clearClickState keysRef = do
    keysState <- readIORef keysRef
    writeIORef keysRef (keysState {InputState.lMouseDown = False, InputState.lMousePrevDown = False})

readTextFile :: FilePath -> IO String
readTextFile path = fromJSString <$> JS.fetchText (JS.jsString path)

loadingComplete :: IO ()
loadingComplete = JS.setGameReady

getDisplayScale :: IO Double
getDisplayScale = realToFrac . JS.valAsFloat <$> JS.getDisplayScale

when :: Bool -> IO () -> IO ()
when True io = io
when False _ = return ()
