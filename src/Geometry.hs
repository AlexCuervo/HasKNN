-- | Geometría vectorial: métricas de distancia para k-NN.
-- Dependencias: Domain.
-- Implementado Día 2: distanciaEuclidiana y distanciaMuestra.

module Geometry where

import Domain
import Data.List (foldl')

-- | Distancia Euclidiana entre dos vectores en R^n.
-- D(V1, V2) = sqrt(sum (x_i - y_i)^2)
-- Implementada de forma pura usando zipWith y foldl'.
distanciaEuclidiana :: Vector -> Vector -> Float
distanciaEuclidiana v1 v2 =
  sqrt $ foldl' (+) 0 $ zipWith (\x y -> (x - y) ^ 2) v1 v2

-- | Asocia una muestra con la distancia calculada respecto a un vector objetivo.
distanciaMuestra :: Vector -> Muestra -> Vecino
distanciaMuestra objetivo muestra =
  Vecino
    { muestraAsociada = muestra
    , distanciaCalculada = distanciaEuclidiana objetivo (caracteristicas muestra)
    }
