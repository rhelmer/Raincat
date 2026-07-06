{-# LANGUAGE OverloadedStrings #-}
module Main where

import GHC.Wasm.Prim
import Game.GameInit
import Settings.DisplaySettings as DisplaySettings
import qualified Nxt.Graphics as NG
import Data.IORef
import Program.Program
import Platform
import World.World

foreign export javascript "main" main :: IO ()

main :: IO ()
main = do
    let (w, h) = screenRes
    initWindow w h "Raincat"
    NG.initGraphics screenResWidth screenResHeight

    worldState <- gameInit
    worldStateRef <- newIORef worldState

    setupInput (keysStateRef worldState) (mousePosRef worldState)

    let loop = do
            programMain worldStateRef
            programDraw worldStateRef
            addTimerCallback refreshMS loop

    loop
