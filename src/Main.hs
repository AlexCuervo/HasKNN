-- | Punto de entrada CLI del clasificador k-NN (Día 6).
-- Flujo completo de consola según doc.md sección 3.5.
-- Todo el motor de cálculo permanece puro; solo Main.hs hace IO.

module Main where

import System.IO (hFlush, stdout)
import DataAccess (parsearCSV, dividirDatasetConBarajo)
import Evaluation (evaluarModelo)
import Domain (ResultadoEvaluacion(..))

main :: IO ()
main = runProgram

runProgram :: IO ()
runProgram = do
  putStrLn "=== HasKNN - k-NN Classifier ==="
  putStr "CSV file path: "
  hFlush stdout
  ruta <- getLine
  putStr "Value of k: "
  hFlush stdout
  kStr <- getLine
  let k = read kStr :: Int
  contenido <- readFile ruta
  let datos = parsearCSV contenido
  let (entrenamiento, prueba) = dividirDatasetConBarajo 42 0.8 datos
  let resultado = evaluarModelo k entrenamiento prueba
  putStrLn "--- Evaluation report ---"
  putStrLn ("Total samples tested: " ++ show (totalMuestras resultado))
  putStrLn ("Hits: " ++ show (aciertos resultado))
  putStrLn ("Accuracy: " ++ show (precision resultado) ++ "%")
  putStrLn ""
  putStr "Press Enter to exit, or 'r' to run again: "
  hFlush stdout
  option <- getLine
  case option of
    "" -> return ()
    "r" -> runProgram
    "R" -> runProgram
    _  -> do
      putStrLn "Invalid option. Exiting..."
      return ()
