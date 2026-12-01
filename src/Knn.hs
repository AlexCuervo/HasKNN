-- | Algoritmo k-NN: selección de vecinos y votación por mayoría.
-- Dependencias: Domain, Geometry.
-- Implementado Día 3: obtenerKVecinos, votacionMayoria, clasificar.

module Knn where

import Domain
import Geometry
import Data.List (sortOn, group, maximumBy, sort)
import Data.Ord (comparing)

-- | Obtiene los k vecinos más cercanos de un vector objetivo.
-- Utiliza evaluación perezosa: ordena y toma solo los primeros k elementos.
obtenerKVecinos :: Int -> [Muestra] -> Vector -> [Vecino]
obtenerKVecinos k entrenamiento objetivo =
  take k (sortOn distanciaCalculada (map (distanciaMuestra objetivo) entrenamiento))

-- | Votación por mayoría entre los k vecinos seleccionados.
-- Extrae etiquetas, las ordena alfabéticamente, agrupa idénticas y
-- selecciona el grupo de mayor longitud.
votacionMayoria :: [Vecino] -> Etiqueta
votacionMayoria vecinos =
  let etiquetas = map (etiqueta . muestraAsociada) vecinos
      etiquetasOrdenadas = sort etiquetas
      grupos = group etiquetasOrdenadas
      grupoMayor = maximumBy (comparing length) grupos
  in head grupoMayor

-- | Clasifica un vector desconocido dado k y un conjunto de entrenamiento.
clasificar :: Int -> [Muestra] -> Vector -> Etiqueta
clasificar k entrenamiento objetivo =
  votacionMayoria (obtenerKVecinos k entrenamiento objetivo)
