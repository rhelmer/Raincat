module Platform
    (getWindowSize,
     postRedisplay,
     addTimerCallback,
     initWindow,
     runMainLoop,
     setupInput,
     readTextFile) where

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
addTimerCallback _ action = do
    cb <- JS.jsFuncFromHs_ (\_ -> action)
    JS.scheduleFrame cb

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

readTextFile :: FilePath -> IO String
readTextFile path = fromJSString <$> JS.fetchText (JS.jsString path)

when :: Bool -> IO () -> IO ()
when True io = io
when False _ = return ()
