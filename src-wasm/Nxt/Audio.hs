module Nxt.Audio
    (Music,
     initAudio,
     loadMusic,
     playMusic) where

import qualified Nxt.JsFFI as JS

type Music = String

initAudio :: IO ()
initAudio = return ()

loadMusic :: String -> IO Music
loadMusic = return

playMusic :: Music -> IO ()
playMusic path = JS.playMusicUrl (JS.jsString path)
