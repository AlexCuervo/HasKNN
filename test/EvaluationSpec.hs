-- | Pruebas unitarias para Evaluation.hs (Día 5).
-- Ejecutar en GHCi:
--   ghci test/EvaluationSpec.hs src/Domain.hs src/Geometry.hs src/Knn.hs src/Evaluation.hs
--   runEvaluationTests
--
-- O compilar y ejecutar directamente:
--   ghc -o test_evaluation test/EvaluationSpec.hs src/Domain.hs src/Geometry.hs src/Knn.hs src/Evaluation.hs
--   test_evaluation

module EvaluationSpec where

import Domain
import Geometry
import Knn
import Evaluation
import Control.Monad (when)

-- | Comprueba si dos Float son aproximadamente iguales (tolerancia 0.01).
aproxEq :: Float -> Float -> Bool
aproxEq a b = abs (a - b) < 0.01

-- | Resultado de una prueba individual.
data TestResult = TestResult
  { testNombre   :: String
  , testPasa     :: Bool
  , testEsperado :: String
  , testObtenido :: String
  } deriving (Show)

-- | Conjunto de entrenamiento controlado para pruebas de evaluación.
entrenamientoPrueba :: [Muestra]
entrenamientoPrueba =
  [ Muestra 1 [1.0, 1.0] "A"
  , Muestra 2 [2.0, 2.0] "B"
  , Muestra 3 [1.1, 1.1] "A"
  , Muestra 4 [2.1, 2.1] "B"
  ]

-- | Casos de prueba para evaluarModelo.
-- Cada tupla: (nombre, k, entrenamiento, prueba, totalEsperado, aciertosEsperados, precisionEsperada)
casosEvaluarModelo :: [(String, Int, [Muestra], [Muestra], Int, Int, Float)]
casosEvaluarModelo =
  [ ( "100% aciertos: todas las predicciones coinciden"
    , 1
    , entrenamientoPrueba
    , [ Muestra 10 [1.0, 1.0] "A"   -- predicción: A (vecino más cercano: Muestra 1 "A")
      , Muestra 11 [2.0, 2.0] "B"   -- predicción: B (vecino más cercano: Muestra 2 "B")
      , Muestra 12 [1.1, 1.1] "A"   -- predicción: A (vecino más cercano: Muestra 3 "A")
      ]
    , 3, 3, 100.0
    )
  , ( "0% aciertos: ninguna predicción coincide"
    , 1
    , entrenamientoPrueba
    , [ Muestra 20 [1.0, 1.0] "B"   -- predicción: A, real: B  -> fallo
      , Muestra 21 [2.0, 2.0] "A"   -- predicción: B, real: A  -> fallo
      ]
    , 2, 0, 0.0
    )
  , ( "Aciertos parciales: 2 de 3 = 66.67%"
    , 1
    , entrenamientoPrueba
    , [ Muestra 30 [1.0, 1.0] "A"   -- predicción: A, real: A  -> acierto
      , Muestra 31 [2.0, 2.0] "A"   -- predicción: B, real: A  -> fallo
      , Muestra 32 [1.1, 1.1] "A"   -- predicción: A, real: A  -> acierto
      ]
    , 3, 2, 66.6667
    )
  , ( "Conjunto de prueba vacío: total=0, precisión=0.0 (sin división por cero)"
    , 1
    , entrenamientoPrueba
    , []
    , 0, 0, 0.0
    )
  , ( "Entrenamiento vacío: total=1, aciertos=0, precisión=0.0"
    , 1
    , []
    , [ Muestra 40 [1.0, 1.0] "A" ]
    , 1, 0, 0.0
    )
  ]

-- | Ejecuta una prueba individual de evaluarModelo.
ejecutarTestEvaluarModelo :: (String, Int, [Muestra], [Muestra], Int, Int, Float) -> IO TestResult
ejecutarTestEvaluarModelo (nombre, k, entrenamiento, prueba, esperadoTotal, esperadoAciertos, esperadoPrecision) = do
  let obtenido = evaluarModelo k entrenamiento prueba
  let pasaTotal   = totalMuestras obtenido == esperadoTotal
  let pasaAciertos = aciertos obtenido == esperadoAciertos
  let pasaPrecision = aproxEq (precision obtenido) esperadoPrecision
  let pasa = pasaTotal && pasaAciertos && pasaPrecision
  return TestResult
    { testNombre = nombre
    , testPasa = pasa
    , testEsperado = "total=" ++ show esperadoTotal ++ ", aciertos=" ++ show esperadoAciertos ++ ", precisión=" ++ show esperadoPrecision
    , testObtenido = "total=" ++ show (totalMuestras obtenido) ++ ", aciertos=" ++ show (aciertos obtenido) ++ ", precisión=" ++ show (precision obtenido)
    }

-- | Verifica que ResultadoEvaluacion tiene los campos correctos (totalMuestras, aciertos, precision).
testCamposResultadoEvaluacion :: IO TestResult
testCamposResultadoEvaluacion = do
  let r = ResultadoEvaluacion { totalMuestras = 5, aciertos = 3, precision = 60.0 }
  let pasa = totalMuestras r == 5 && aciertos r == 3 && aproxEq (precision r) 60.0
  return TestResult
    { testNombre = "ResultadoEvaluacion tiene los campos correctos"
    , testPasa = pasa
    , testEsperado = "totalMuestras=5, aciertos=3, precision=60.0"
    , testObtenido = "totalMuestras=" ++ show (totalMuestras r) ++ ", aciertos=" ++ show (aciertos r) ++ ", precision=" ++ show (precision r)
    }

-- | Imprime el resultado de una prueba.
imprimirResultado :: TestResult -> IO ()
imprimirResultado r = do
  let estado = if testPasa r then "PASS" else "FAIL"
  putStrLn (estado ++ " | " ++ testNombre r)
  when (not (testPasa r)) $ do
    putStrLn ("  Esperado: " ++ testEsperado r)
    putStrLn ("  Obtenido: " ++ testObtenido r)

-- | Ejecuta todas las pruebas de evaluarModelo.
runEvaluarModeloTests :: IO [TestResult]
runEvaluarModeloTests = do
  putStrLn "=== Pruebas de evaluarModelo ==="
  mapM ejecutarTestEvaluarModelo casosEvaluarModelo >>= \resultados -> do
    mapM_ imprimirResultado resultados
    return resultados

-- | Ejecuta todas las pruebas del módulo Evaluation.
runEvaluationTests :: IO ()
runEvaluationTests = do
  putStrLn ">>> Ejecutando pruebas de Evaluation.hs"
  putStrLn ""
  res1 <- runEvaluarModeloTests
  putStrLn ""
  r2 <- testCamposResultadoEvaluacion
  imprimirResultado r2
  putStrLn ""
  let res2 = [r2]
  let total = length res1 + length res2
  let pasadas = length (filter testPasa (res1 ++ res2))
  let fallidas = total - pasadas
  putStrLn (">>> Resultado: " ++ show pasadas ++ "/" ++ show total ++ " pruebas pasadas")
  if fallidas == 0
    then putStrLn ">>> ¡Todas las pruebas pasaron!"
    else putStrLn (">>> ATENCIÓN: " ++ show fallidas ++ " prueba(s) fallaron.")
