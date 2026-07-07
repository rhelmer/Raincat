{-# LANGUAGE MultilineStrings #-}
module Nxt.JsFFI where

import GHC.Wasm.Prim
import Data.String (IsString(..))

type JSFunction = JSVal

foreign import javascript unsafe "globalThis.__raincat.ctx"
    getCanvasContext :: IO JSVal

foreign import javascript unsafe "globalThis.__raincat.canvas"
    getCanvas :: IO JSVal

foreign import javascript unsafe "globalThis.__raincat.canvas.width = $1; globalThis.__raincat.canvas.height = $2"
    setCanvasSize :: Int -> Int -> IO ()

foreign import javascript unsafe "globalThis.__raincat.nextTextureId++"
    allocTextureId :: IO JSVal

foreign import javascript unsafe "globalThis.__raincat.textures.set($1, $2)"
    storeTexture :: Int -> JSVal -> IO ()

foreign import javascript unsafe "globalThis.__raincat.textures.get($1)"
    getTexture :: Int -> IO JSVal

foreign import javascript safe
  "return await globalThis.__raincat.fetchBitmap($1)"
    loadImageBitmap :: JSString -> IO JSVal

foreign import javascript safe
  "return await globalThis.__raincat.fetchBitmapBatch($1)"
    loadImageBitmapBatch :: JSVal -> IO JSVal

foreign import javascript unsafe "[]"
    emptyJSArray :: IO JSVal

foreign import javascript unsafe "$1.push($2); return $1"
    jsArrayPush :: JSVal -> JSString -> IO JSVal

foreign import javascript unsafe "$1[$2]"
    arrayAt :: JSVal -> Int -> IO JSVal

foreign import javascript unsafe "$1.length"
    arrayLength :: JSVal -> Int

foreign import javascript unsafe "globalThis.__raincat.ctx.save()"
    ctxSave :: IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.restore()"
    ctxRestore :: IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.translate($1, $2)"
    ctxTranslate :: Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.scale($1, $2)"
    ctxScale :: Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.globalAlpha = $1"
    ctxSetAlpha :: Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.drawImage($1, $2, $3, $4, $5)"
    ctxDrawImageAt :: JSVal -> Float -> Float -> Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.drawImage($1, $2, $3, $4, $5, $6, $7, $8, $9)"
    ctxDrawImage :: JSVal -> Float -> Float -> Float -> Float -> Float -> Float -> Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.fillStyle = $1"
    ctxSetFillStyle :: JSString -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.fillRect($1, $2, $3, $4)"
    ctxFillRect :: Float -> Float -> Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.font = $1"
    ctxSetFont :: JSString -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.fillText($1, $2, $3)"
    ctxFillText :: JSString -> Float -> Float -> IO ()

foreign import javascript unsafe
  "globalThis.__raincat.drawGameText($1, $2, $3, $4, $5, $6, $7)"
    drawGameText :: JSString -> Float -> Float -> Float -> Float -> Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.beginPath()"
    ctxBeginPath :: IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.moveTo($1, $2)"
    ctxMoveTo :: Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.lineTo($1, $2)"
    ctxLineTo :: Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.closePath()"
    ctxClosePath :: IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.fill()"
    ctxFill :: IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.clearRect(0, 0, globalThis.__raincat.canvas.width, globalThis.__raincat.canvas.height)"
    ctxClear :: IO ()

foreign import javascript unsafe "globalThis.__raincat.setGameReady()"
    setGameReady :: IO ()

foreign import javascript unsafe "globalThis.__raincat.scheduleFrame($1)"
    scheduleFrame :: JSFunction -> IO ()

foreign import javascript unsafe "globalThis.__raincat.playMusic($1)"
    playMusicUrl :: JSString -> IO ()

foreign import javascript safe "return await (await fetch($1)).text()"
    fetchText :: JSString -> IO JSString

foreign import javascript unsafe "globalThis.__raincat.bindInput($1, $2)"
    bindInput :: JSFunction -> JSFunction -> IO ()

foreign import javascript unsafe "globalThis.__raincat.getMousePos()"
    getMousePos :: IO JSVal

foreign import javascript unsafe "globalThis.__raincat.getDisplayScale()"
    getDisplayScale :: IO JSVal

foreign import javascript unsafe "globalThis.__raincat.ctx.rect($1, $2, $3, $4)"
    ctxRect :: Float -> Float -> Float -> Float -> IO ()

foreign import javascript unsafe "globalThis.__raincat.ctx.clip()"
    ctxClip :: IO ()

foreign import javascript unsafe
  "globalThis.__raincat.fillOpaqueRect($1, $2, $3, $4, $5, $6, $7, $8)"
    fillOpaqueRect :: Float -> Float -> Float -> Float -> Float -> Float -> Float -> Float -> IO ()

foreign import javascript "wrapper"
    jsFuncFromHs :: (JSVal -> IO JSVal) -> IO JSVal

jsFuncFromHs_ :: (JSVal -> IO ()) -> IO JSVal
jsFuncFromHs_ func =
    jsFuncFromHs (\val -> do
        func val
        return val)

foreign import javascript "wrapper"
    jsFuncFromHs2 :: (JSVal -> JSVal -> IO ()) -> IO JSVal

foreign import javascript "wrapper"
    jsFuncFromHs4 :: (JSVal -> JSVal -> JSVal -> JSVal -> IO ()) -> IO JSVal

foreign import javascript "$2[$1]"
    getProperty :: JSString -> JSVal -> IO JSVal

foreign import javascript "$1"
    valAsFloat :: JSVal -> Float

foreign import javascript "$1"
    valAsInt :: JSVal -> Int

foreign import javascript "$1"
    valAsString :: JSVal -> JSString

jsString :: String -> JSString
jsString = toJSString

colorToCss :: Double -> Double -> Double -> Double -> JSString
colorToCss r g b a =
    toJSString $ "rgba(" ++ show r ++ "," ++ show g ++ "," ++ show b ++ "," ++ show a ++ ")"

screenHeight :: Float
screenHeight = 768.0

flipY :: Float -> Float
flipY y = screenHeight - y
