-- | Pruebas unitarias para Knn.hs (Día 3).
-- Ejecutar en GHCi:
--   ghci test/KnnSpec.hs src/Domain.hs src/Geometry.hs src/Knn.hs
--   runKnnTests
--
-- O compilar y ejecutar directamente:
--   ghc -o test_knn test/KnnSpec.hs src/Domain.hs src/Geometry.hs src/Knn.hs
--   test_knn

module KnnSpec where

import Domain
import Geometry
import Knn
import Data.List (sort)
import Control.Monad (when)

-- | Conjunto de entrenamiento pequeño y controlado para pruebas.
entrenamientoPrueba :: [Muestra]
entrenamientoPrueba =
  [ Muestra 1 [1.0, 1.0] "A"
  , Muestra 2 [2.0, 2.0] "B"
  , Muestra 3 [1.1, 1.1] "A"
  , Muestra 4 [2.1, 2.1] "B"
  , Muestra 5 [0.0, 0.0] "A"
  , Muestra 6 [3.0, 3.0] "B"
  ]

-- | Resultado de una prueba individual.
data TestResult = TestResult
  { testNombre   :: String
  , testPasa     :: Bool
  , testEsperado :: String
  , testObtenido :: String
  } deriving (Show)

-- | Comprueba si dos String son iguales.
iguales :: String -> String -> Bool
iguales a b = a == b

-- | Casos de prueba para obtenerKVecinos.
-- Cada tupla: (nombre, k, vectorObjetivo, numeroEsperadoDeVecinos)
casosObtenerKVecinos :: [(String, Int, Vector, Int)]
casosObtenerKVecinos =
  [ ( "k=1 devuelve 1 vecino"
    , 1
    , [1.0, 1.0]
    , 1
    )
  , ( "k=3 devuelve 3 vecinos"
    , 3
    , [1.0, 1.0]
    , 3
    )
  , ( "k=5 devuelve 5 vecinos (todos los disponibles)"
    , 5
    , [1.0, 1.0]
    , 5
    )
  , ( "k=10 devuelve solo los 6 disponibles (no hay más)"
    , 10
    , [1.0, 1.0]
    , 6
    )
  , ( "los vecinos están ordenados por distancia ascendente"
    , 3
    , [1.0, 1.0]
    , 3  -- solo verificamos cantidad; el orden se verifica por separado
    )
  ]

-- | Ejecuta una prueba individual de obtenerKVecinos.
ejecutarTestObtenerKVecinos :: (String, Int, Vector, Int) -> IO TestResult
ejecutarTestObtenerKVecinos (nombre, k, objetivo, esperadoCount) = do
  let vecinos = obtenerKVecinos k entrenamientoPrueba objetivo
  let obtenidoCount = length vecinos
  let pasa = obtenidoCount == esperadoCount
  -- Verificar que están ordenados por distancia ascendente (si hay al menos 2)
  let ordenado = if length vecinos >= 2
        then all (\(i, j) -> distanciaCalculada (vecinos !! i) <= distanciaCalculada (vecinos !! j))
                 [(i, i+1) | i <- [0 .. length vecinos - 2]]
        else True
  let pasaFinal = pasa && ordenado
  return TestResult
    { testNombre = nombre
    , testPasa = pasaFinal
    , testEsperado = show esperadoCount ++ " vecinos ordenados por distancia"
    , testObtenido = show obtenidoCount ++ " vecinos (ordenado: " ++ show ordenado ++ ")"
    }

-- | Casos de prueba para votacionMayoria.
-- Cada tupla: (nombre, listaDeVecinos, etiquetaEsperada)
casosVotacionMayoria :: [(String, [Vecino], Etiqueta)]
casosVotacionMayoria =
  [ ( "mayoría clara de A"
    , [ Vecino (Muestra 1 [1.0, 1.0] "A") 0.1
      , Vecino (Muestra 2 [1.1, 1.1] "A") 0.2
      , Vecino (Muestra 3 [2.0, 2.0] "B") 0.5
      ]
    , "A"
    )
  , ( "mayoría clara de B"
    , [ Vecino (Muestra 1 [2.0, 2.0] "B") 0.1
      , Vecino (Muestra 2 [2.1, 2.1] "B") 0.2
      , Vecino (Muestra 3 [1.0, 1.0] "A") 0.5
      ]
    , "B"
    )
  , ( "un solo vecino devuelve su etiqueta"
    , [ Vecino (Muestra 1 [5.0, 5.0] "C") 0.0 ]
    , "C"
    )
  , ( "todos mismos devuelven esa etiqueta"
    , [ Vecino (Muestra 1 [1.0, 1.0] "X") 0.1
      , Vecino (Muestra 2 [2.0, 2.0] "X") 0.2
      , Vecino (Muestra 3 [3.0, 3.0] "X") 0.3
      ]
    , "X"
    )
  ]

-- | Ejecuta una prueba individual de votacionMayoria.
ejecutarTestVotacionMayoria :: (String, [Vecino], Etiqueta) -> IO TestResult
ejecutarTestVotacionMayoria (nombre, vecinos, esperado) = do
  let obtenido = votacionMayoria vecinos
  let pasa = iguales obtenido esperado
  return TestResult
    { testNombre = nombre
    , testPasa = pasa
    , testEsperado = esperado
    , testObtenido = obtenido
    }

-- | Casos de prueba para clasificar.
-- Cada tupla: (nombre, k, vectorObjetivo, etiquetaEsperada)
casosClasificar :: [(String, Int, Vector, Etiqueta)]
casosClasificar =
  [ ( "clasificar punto cercano a A con k=1"
    , 1
    , [1.0, 1.0]
    , "A"
    )
  , ( "clasificar punto cercano a B con k=1"
    , 1
    , [2.0, 2.0]
    , "B"
    )
  , ( "clasificar punto intermedio con k=3 (mayoría A)"
    , 3
    , [1.0, 1.0]
    , "A"
    )
  , ( "clasificar punto intermedio con k=5"
    , 5
    , [1.5, 1.5]
    , "A"  -- vecinos más cercanos: A(1.1,1.1), A(1,1), B(2,2), A(0,0), B(2.1,2.1) -> 3 A, 2 B
    )
  ]

-- | Ejecuta una prueba individual de clasificar.
ejecutarTestClasificar :: (String, Int, Vector, Etiqueta) -> IO TestResult
ejecutarTestClasificar (nombre, k, objetivo, esperado) = do
  let obtenido = clasificar k entrenamientoPrueba objetivo
  let pasa = iguales obtenido esperado
  return TestResult
    { testNombre = nombre
    , testPasa = pasa
    , testEsperado = esperado
    , testObtenido = obtenido
    }

-- | Imprime el resultado de una prueba.
imprimirResultado :: TestResult -> IO ()
imprimirResultado r = do
  let estado = if testPasa r then "PASS" else "FAIL"
  putStrLn (estado ++ " | " ++ testNombre r)
  when (not (testPasa r)) $ do
    putStrLn ("  Esperado: " ++ testEsperado r)
    putStrLn ("  Obtenido: " ++ testObtenido r)

-- | Ejecuta todas las pruebas de obtenerKVecinos.
runObtenerKVecinosTests :: IO [TestResult]
runObtenerKVecinosTests = do
  putStrLn "=== Pruebas de obtenerKVecinos ==="
  mapM ejecutarTestObtenerKVecinos casosObtenerKVecinos >>= \resultados -> do
    mapM_ imprimirResultado resultados
    return resultados

-- | Ejecuta todas las pruebas de votacionMayoria.
runVotacionMayoriaTests :: IO [TestResult]
runVotacionMayoriaTests = do
  putStrLn "=== Pruebas de votacionMayoria ==="
  mapM ejecutarTestVotacionMayoria casosVotacionMayoria >>= \resultados -> do
    mapM_ imprimirResultado resultados
    return resultados

-- | Ejecuta todas las pruebas de clasificar.
runClasificarTests :: IO [TestResult]
runClasificarTests = do
  putStrLn "=== Pruebas de clasificar ==="
  mapM ejecutarTestClasificar casosClasificar >>= \resultados -> do
    mapM_ imprimirResultado resultados
    return resultados

-- | Ejecuta todas las pruebas del módulo Knn.
runKnnTests :: IO ()
runKnnTests = do
  putStrLn ">>> Ejecutando pruebas de Knn.hs"
  putStrLn ""
  res1 <- runObtenerKVecinosTests
  putStrLn ""
  res2 <- runVotacionMayoriaTests
  putStrLn ""
  res3 <- runClasificarTests
  putStrLn ""
  let total = length res1 + length res2 + length res3
  let pasadas = length (filter testPasa (res1 ++ res2 ++ res3))
  let fallidas = total - pasadas
  putStrLn (">>> Resultado: " ++ show pasadas ++ "/" ++ show total ++ " pruebas pasadas")
  if fallidas == 0
    then putStrLn ">>> ¡Todas las pruebas pasaron!"
    else putStrLn (">>> ATENCIÓN: " ++ show fallidas ++ " prueba(s) fallaron.")
