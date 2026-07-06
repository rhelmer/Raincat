module Game.GameInput
    (gameInputKey,
     gameInputMouseButton,
     gameMotion) where

import Data.IORef
import Input.InputState as InputState
import Settings.DisplaySettings as DisplaySettings

gameMotion :: IORef InputState.MousePos -> Int -> Int -> IO ()
gameMotion mousePosRef posX posY =
    writeIORef mousePosRef (InputState.MousePos posX (truncate DisplaySettings.screenResHeight - posY))

gameInputKey :: IORef InputState.KeysState -> String -> Bool -> IO ()
gameInputKey keysStateRef key down = do
    keysState <- readIORef keysStateRef
    writeIORef keysStateRef $ case key of
        "ArrowUp"    -> keysState {upKeyDown = down}
        "ArrowDown"  -> keysState {downKeyDown = down}
        "ArrowLeft"  -> keysState {leftKeyDown = down}
        "ArrowRight" -> keysState {rightKeyDown = down}
        " "          -> keysState {spaceKeyDown = down}
        "Escape"     -> keysState {escKeyDown = down}
        _            -> keysState

gameInputMouseButton :: IORef InputState.KeysState -> Int -> Bool -> IO ()
gameInputMouseButton keysStateRef button down = do
    keysState <- readIORef keysStateRef
    case button of
        0 -> writeIORef keysStateRef (keysState {lMousePrevDown = lMouseDown keysState, lMouseDown = down})
        2 -> writeIORef keysStateRef (keysState {rMouseDown = down})
        _ -> return ()
