{-# LANGUAGE OverloadedStrings #-}
module Main where

import GHC.Wasm.Prim
import Game.GameInit
import Settings.DisplaySettings as DisplaySettings
import qualified Nxt.Graphics as NG
import Data.IORef
import Control.Monad (join)
import Program.Program
import Platform
import World.World
import qualified Nxt.JsFFI as JS

foreign export javascript "main" main :: IO ()

main :: IO ()
main = do
    let (w, h) = screenRes
    initWindow w h "Raincat"
    NG.initGraphics screenResWidth screenResHeight

    worldState <- gameInit
    loadingComplete
    clearClickState (keysStateRef worldState)
    worldStateRef <- newIORef worldState

    setupInput (keysStateRef worldState) (mousePosRef worldState)

    -- One stable JS callback for the whole session; creating a new wrapper each
    -- frame leaks stable pointers and eventually stalls the browser.
    loopRef <- newIORef (return ())
    loopCb <- JS.jsFuncFromHs_ (\_ -> join (readIORef loopRef))
    let loop = do
            ws <- readIORef worldStateRef
            pollInput (mousePosRef ws)
            programMain worldStateRef
            programDraw worldStateRef
            JS.scheduleFrame loopCb
    writeIORef loopRef loop
    loop
