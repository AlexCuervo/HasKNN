-- | Evaluación de desempeño: métricas de accuracy.
-- Dependencias: Domain, Knn.
-- Implementado Día 5: evaluarModelo.

module Evaluation where

import Domain
import Knn (clasificar)

-- | Evalúa el modelo k-NN sobre un conjunto de prueba.
--
-- Para cada muestra del conjunto de prueba, clasifica sus características
-- contra el entrenamiento usando `clasificar` (de Knn.hs), compara la
-- predicción con la etiqueta real, y cuenta total de muestras y aciertos.
-- La precisión se calcula como aciertos / total * 100; si total == 0,
-- la precisión es 0.0 (evita división por cero).
--
-- Nota sobre entrenamiento vacío: `clasificar` llama a `votacionMayoria`,
-- que usa `head` sobre la lista de grupos; con entrenamiento vacío esa lista
-- está vacía y se lanza un error en tiempo de ejecución. Por ello,
-- `evaluarModelo` devuelve 0 aciertos y precisión 0.0 cuando el entrenamiento
-- está vacío, sin invocar a `clasificar`.
--
-- Función pura, sin IO.
evaluarModelo :: Int -> [Muestra] -> [Muestra] -> ResultadoEvaluacion
evaluarModelo k entrenamiento prueba =
  let total = length prueba
      aciertos =
        if null entrenamiento
          then 0
          else length (filter id (map (\m -> etiqueta m == clasificar k entrenamiento (caracteristicas m)) prueba))
      precision = if total == 0 then 0.0 else (fromIntegral aciertos / fromIntegral total) * 100.0
  in ResultadoEvaluacion { totalMuestras = total, aciertos = aciertos, precision = precision }
