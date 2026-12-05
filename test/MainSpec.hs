-- | Módulo de prueba: especificación de comportamiento del clasificador (Día 6).
-- Pruebas puras sobre las funciones que Main.hs usa, más una prueba de
-- integración que simula el flujo completo con datos en memoria.

module MainSpec where

import Domain (Muestra(..), ResultadoEvaluacion(..))
import DataAccess (parsearCSV, dividirDataset)
import Knn (clasificar)
import Evaluation (evaluarModelo)
import Data.List (isPrefixOf)

-- | Resultado de una prueba individual.
data TestResult = TestResult
  { nombreTest :: String
  , resultadoTest :: Bool
  } deriving (Show)

-- | Ejecuta una prueba y devuelve su resultado.
testCase :: String -> Bool -> TestResult
testCase nombre ok = TestResult { nombreTest = nombre, resultadoTest = ok }

-- | Imprime el resultado de una prueba (PASS/FAIL).
imprimirResultado :: TestResult -> IO ()
imprimirResultado (TestResult nombre ok) =
  putStrLn (if ok then "PASS: " ++ nombre else "FAIL: " ++ nombre)

-- | Cuenta cuántas pruebas pasaron.
contarPasadas :: [TestResult] -> Int
contarPasadas = length . filter resultadoTest

-- | Ejecuta todas las pruebas e imprime un resumen.
runMainTests :: IO ()
runMainTests = do
  putStrLn "=== Ejecutando pruebas de MainSpec ==="
  let pruebas = todasLasPruebas
  mapM_ imprimirResultado pruebas
  let pasadas = contarPasadas pruebas
  let total = length pruebas
  putStrLn ("--- Resumen: " ++ show pasadas ++ " de " ++ show total ++ " pruebas pasaron ---")
  if pasadas == total
    then putStrLn "TODAS LAS PRUEBAS PASARON"
    else putStrLn "ALGUNAS PRUEBAS FALLARON"

-- | Lista de todas las pruebas.
todasLasPruebas :: [TestResult]
todasLasPruebas =
  [ testCase "parsearCSV lee cabecera y datos correctamente" testParsearCSV
  , testCase "dividirDataset respeta proporción 0.8" testDividirDataset
  , testCase "evaluarModelo con entrenamiento vacío devuelve precisión 0" testEvaluarEntrenamientoVacio
  , testCase "clasificar predice etiqueta de muestra conocida" testClasificarConocida
  , testCase "integración: flujo completo con datos en memoria" testIntegracionFlujoCompleto
  ]

-- --- Pruebas unitarias ---

testParsearCSV :: Bool
testParsearCSV =
  let csv = "1.0,2.0,A\n3.0,4.0,B\n\n5.0,6.0,A\n"
      datos = parsearCSV csv
  in  length datos == 3
     && idMuestra (datos !! 0) == 1
     && caracteristicas (datos !! 0) == [1.0, 2.0]
     && etiqueta (datos !! 0) == "A"
     && idMuestra (datos !! 1) == 2
     && etiqueta (datos !! 1) == "B"
     && idMuestra (datos !! 2) == 3
     && etiqueta (datos !! 2) == "A"

testDividirDataset :: Bool
testDividirDataset =
  let datos = [ Muestra 1 [1.0] "A"
              , Muestra 2 [2.0] "B"
              , Muestra 3 [3.0] "A"
              , Muestra 4 [4.0] "B"
              , Muestra 5 [5.0] "A"
              ]
      (entrenamiento, prueba) = dividirDataset 0.8 datos
  in  length entrenamiento == 4
     && length prueba == 1
     && head entrenamiento == Muestra 1 [1.0] "A"
     && head prueba == Muestra 5 [5.0] "A"

testEvaluarEntrenamientoVacio :: Bool
testEvaluarEntrenamientoVacio =
  let prueba = [ Muestra 1 [1.0] "A", Muestra 2 [2.0] "B" ]
      resultado = evaluarModelo 3 [] prueba
  in  totalMuestras resultado == 2
     && aciertos resultado == 0
     && precision resultado == 0.0

testClasificarConocida :: Bool
testClasificarConocida =
  let entrenamiento = [ Muestra 1 [1.0, 1.0] "A"
                      , Muestra 2 [1.1, 1.1] "A"
                      , Muestra 3 [5.0, 5.0] "B"
                      , Muestra 4 [5.1, 5.1] "B"
                      ]
  in  clasificar 3 entrenamiento [1.0, 1.0] == "A"
     && clasificar 3 entrenamiento [5.0, 5.0] == "B"

-- --- Prueba de integración: flujo completo con datos en memoria ---

testIntegracionFlujoCompleto :: Bool
testIntegracionFlujoCompleto =
  let csv = unlines
            [ "5.1,3.5,1.4,0.2,Iris-setosa"
            , "4.9,3.0,1.4,0.2,Iris-setosa"
            , "6.7,3.1,4.7,1.5,Iris-versicolor"
            , "6.5,3.0,5.5,1.8,Iris-virginica"
            , "6.3,3.3,6.0,2.5,Iris-virginica"
            ]
      datos = parsearCSV csv
      (entrenamiento, prueba) = dividirDataset 0.8 datos
      k = 3
      resultado = evaluarModelo k entrenamiento prueba
  in  totalMuestras resultado >= 1
     && aciertos resultado >= 0
     && precision resultado >= 0.0
     && precision resultado <= 100.0

