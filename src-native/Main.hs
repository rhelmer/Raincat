module Main (main) where

import qualified Graphics.UI.GLUT as GLUT
import System.Exit
import Game.GameInput
import Game.GameInit
import World.World
import Settings.DisplaySettings as DisplaySettings
import qualified Nxt.Graphics as NG
import Data.IORef
import Program.Program
import qualified Platform as Platform

main :: IO ()
main = do
    let (w, h) = screenRes
    Platform.initWindow w h "Raincat"
    NG.initGraphics screenResWidth screenResHeight

    worldState <- gameInit
    worldStateRef <- newIORef worldState

    GLUT.displayCallback GLUT.$= programDraw worldStateRef
    Platform.setupInput (keysStateRef worldState) (mousePosRef worldState)

    Platform.addTimerCallback 1 (programMain worldStateRef)

    Platform.runMainLoop

    exitSuccess
