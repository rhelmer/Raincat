module Input.InputState
    (MousePos(MousePos),
     mouseX,
     mouseY,
     KeysState(KeysState),
     leftKeyDown,
     rightKeyDown,
     downKeyDown,
     upKeyDown,
     lMousePrevDown,
     lMouseDown,
     rMouseDown,
     spaceKeyDown,
     escKeyDown,
     translateMousePos,
     mouseClicked) where

import Settings.DisplaySettings

data KeysState = KeysState
    {
        leftKeyDown         :: Bool,
        rightKeyDown        :: Bool,
        downKeyDown         :: Bool,
        upKeyDown           :: Bool,
        lMousePrevDown      :: Bool,
        lMouseDown          :: Bool,
        rMouseDown          :: Bool,
        spaceKeyDown        :: Bool,
        escKeyDown          :: Bool
    }

data MousePos = MousePos
    {
        mouseX  :: Int,
        mouseY  :: Int
    }

-- translateMousePos
translateMousePos :: MousePos -> Int -> Int -> (Double, Double)
translateMousePos (MousePos x y) winW winH =
    let x' = fromIntegral x
        sW' = screenResWidth
        wW' = fromIntegral winW
        y' = fromIntegral y
        sH' = screenResHeight
        wH' = fromIntegral winH
    in (x' * (sW' / wW'),
        sH' - ((sH' - y') * (sH' / wH')))

mouseClicked :: KeysState -> Bool
mouseClicked keys = lMouseDown keys && not (lMousePrevDown keys)
