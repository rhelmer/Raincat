module Nxt.Color
    (Color4(Color4),
     Color4F) where

data Color4 a = Color4 a a a a
    deriving (Show, Eq)

type Color4F = Color4 Float
