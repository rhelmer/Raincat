module Platform.Types
    (toGLdouble,
     fromGLdouble) where

import Unsafe.Coerce

toGLdouble :: a -> Double
toGLdouble = unsafeCoerce

fromGLdouble :: Double -> Double
fromGLdouble = id
