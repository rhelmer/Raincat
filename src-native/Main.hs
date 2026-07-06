module Main (main) where

import Graphics.UI.GLUT
import System.Exit
import Game.GameInput
import Game.GameInit
import World.World
import Settings.DisplaySettings as DisplaySettings
import qualified Nxt.Graphics as NG
import Data.IORef
import Program.Program
import Platform

main :: IO ()
main = do
    let (w, h) = screenRes
    initWindow w h "Raincat"
    NG.initGraphics screenResWidth screenResHeight

    worldState <- gameInit
    worldStateRef <- newIORef worldState

    displayCallback $= programDraw worldStateRef
    setupInput (keysStateRef worldState) (mousePosRef worldState)

    addTimerCallback 1 (programMain worldStateRef)

    runMainLoop

    exitSuccess
