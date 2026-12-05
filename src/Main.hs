-- | Punto de entrada CLI del clasificador k-NN (Día 6).
-- Flujo completo de consola según doc.md sección 3.5.
-- Todo el motor de cálculo permanece puro; solo Main.hs hace IO.

module Main where

import System.IO (hFlush, stdout)
import DataAccess (parsearCSV, dividirDataset)
import Evaluation (evaluarModelo)
import Domain (ResultadoEvaluacion(..))

main :: IO ()
main = do
  putStrLn "=== HasKNN - Clasificador k-NN ==="
  putStr "Ruta del archivo CSV: "
  hFlush stdout
  ruta <- getLine
  putStr "Valor de k: "
  hFlush stdout
  kStr <- getLine
  let k = read kStr :: Int
  contenido <- readFile ruta
  let datos = parsearCSV contenido
  let (entrenamiento, prueba) = dividirDataset 0.8 datos
  let resultado = evaluarModelo k entrenamiento prueba
  putStrLn "--- Reporte de evaluación ---"
  putStrLn ("Total de muestras probadas: " ++ show (totalMuestras resultado))
  putStrLn ("Aciertos: " ++ show (aciertos resultado))
  putStrLn ("Accuracy: " ++ show (precision resultado) ++ "%")
