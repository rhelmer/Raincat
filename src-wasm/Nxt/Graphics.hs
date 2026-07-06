module Nxt.Graphics
    (begin,
     end,
     initWindow,
     initGraphics,
     toGLdouble,
     fromGLdouble,
     loadTexture,
     freeTexture,
     drawTexture,
     drawTextureFlip,
     drawString,
     drawRect,
     drawPoly,
     worldTransform,
     cycleTextures,
     cycleTextures2,
     repeatTexturesN) where

import Control.Monad
import Nxt.Types hiding (rectX, rectY, rectWidth, rectHeight)
import Nxt.Color
import Platform.Types
import qualified Nxt.JsFFI as JS
import GHC.Wasm.Prim (fromJSString)
import Data.IORef
import System.IO.Unsafe (unsafePerformIO)

{-# NOINLINE transformRef #-}
transformRef :: IORef (Float, Float)
transformRef = unsafePerformIO (newIORef (0, 0))

initWindow :: (Int, Int) -> String -> IO ()
initWindow (w, h) _ = JS.setCanvasSize w h

initGraphics :: Double -> Double -> IO ()
initGraphics _ _ = return ()

begin :: IO ()
begin = JS.ctxClear

end :: IO ()
end = return ()

loadTexture :: String -> IO Nxt.Types.Texture
loadTexture path = do
    bitmap <- JS.loadImageBitmap (JS.jsString path)
    idVal <- JS.allocTextureId
    let texId = JS.valAsInt idVal
    JS.storeTexture texId bitmap
    w <- JS.valAsInt <$> JS.getProperty (JS.jsString "width") bitmap
    h <- JS.valAsInt <$> JS.getProperty (JS.jsString "height") bitmap
    return (Nxt.Types.Texture w h texId)

freeTexture :: Nxt.Types.Texture -> IO ()
freeTexture _ = return ()

drawTexture :: Double -> Double -> Nxt.Types.Texture -> Double -> IO ()
drawTexture x y tex alpha =
    drawTextureFlip x y tex alpha False

drawTextureFlip :: Double -> Double -> Nxt.Types.Texture -> Double -> Bool -> IO ()
drawTextureFlip x y tex alpha flipped = do
    bitmap <- JS.getTexture (textureHandle tex)
    let w = fromIntegral (textureWidth tex) :: Float
        h = fromIntegral (textureHeight tex) :: Float
    (tx, ty) <- readIORef transformRef
    let drawX = tx + realToFrac x
        drawY = JS.flipY (ty + realToFrac y + h)
    JS.ctxSave
    JS.ctxSetAlpha (realToFrac alpha)
    if flipped
        then do
            JS.ctxTranslate (drawX + w) drawY
            JS.ctxScale (-1) 1
            JS.ctxDrawImageAt bitmap 0 0 w h
        else JS.ctxDrawImageAt bitmap drawX drawY w h
    JS.ctxRestore

drawString :: Float -> Float -> String -> Color4 Float -> IO ()
drawString x y str (Color4 r g b a) = do
    (tx, ty) <- readIORef transformRef
    JS.ctxSave
    JS.ctxSetFillStyle (JS.colorToCss (realToFrac r) (realToFrac g) (realToFrac b) (realToFrac a))
    -- OpenGL bitmap fonts used bottom-left baseline; map to canvas top-down.
    JS.ctxFillText (JS.jsString str) (tx + x) (JS.flipY (ty + y))
    JS.ctxRestore

drawRect :: Nxt.Types.Rect -> Color4 Double -> IO ()
drawRect (Rect rx ry rw rh) (Color4 r g b a) = do
    (tx, ty) <- readIORef transformRef
    JS.ctxSave
    JS.ctxSetFillStyle (JS.colorToCss r g b a)
    JS.ctxFillRect (tx + realToFrac rx) (JS.flipY (ty + realToFrac ry + realToFrac rh)) (realToFrac rw) (realToFrac rh)
    JS.ctxRestore

drawPoly :: Nxt.Types.Poly -> Color4 Double -> IO ()
drawPoly (Poly _ points) (Color4 r g b a) = do
    (tx, ty) <- readIORef transformRef
    JS.ctxSave
    JS.ctxSetFillStyle (JS.colorToCss r g b a)
    JS.ctxBeginPath
    case points of
        [] -> return ()
        ((x0, y0):rest) -> do
            JS.ctxMoveTo (tx + realToFrac x0) (JS.flipY (ty + realToFrac y0))
            mapM_ (\(x, y) -> JS.ctxLineTo (tx + realToFrac x) (JS.flipY (ty + realToFrac y))) rest
            JS.ctxClosePath
            JS.ctxFill
    JS.ctxRestore

worldTransform :: Double -> Double -> IO ()
worldTransform worldX worldY =
    writeIORef transformRef (realToFrac worldX, realToFrac worldY)

cycleTextures :: String -> Int -> Int -> IO [Nxt.Types.Texture]
cycleTextures filePath frames frameTime = do
    texLists <- mapM (\n -> loadTexture (filePath ++ show n ++ ".png")) [1..frames]
    let textures = cycle $ foldr ((++) . replicate frameTime) [] texLists
    return textures

cycleTextures2 :: String -> Int -> Int -> Int -> IO [Nxt.Types.Texture]
cycleTextures2 filePath frames lastFrame frameTime = do
    texLists <- mapM (\n -> loadTexture (filePath ++ show n ++ ".png")) [1..frames]
    texLists2 <- loadTexture (filePath ++ show lastFrame ++ ".png")
    let textures = foldr ((++) . replicate frameTime) (repeat texLists2) texLists
    return textures

repeatTexturesN :: String -> Int -> Int -> Int -> Int -> Int -> Int -> IO [Nxt.Types.Texture]
repeatTexturesN filePath frames startRepeat endRepeat nRepeats lastFrame frameTime = do
    texLists <- mapM (\n -> loadTexture (filePath ++ show n ++ ".png")) [1..frames]
    repeatTexLists <- mapM (\n -> loadTexture (filePath ++ show n ++ ".png")) [startRepeat..endRepeat]
    endTexLists <- mapM (\n -> loadTexture (filePath ++ show n ++ ".png")) [(endRepeat + 1)..lastFrame]
    let textures = replicate 60 (last endTexLists)
                   ++ foldr ((++) . replicate frameTime) [] texLists
                   ++ take (nRepeats * frameTime * (endRepeat - startRepeat)) (cycle $ foldr ((++) . replicate frameTime) [] repeatTexLists)
                   ++ foldr ((++) . replicate frameTime) (repeat $ last endTexLists) endTexLists
    return textures
