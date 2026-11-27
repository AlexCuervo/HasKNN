-- | Pruebas unitarias para Geometry.hs (Día 2).
-- Ejecutar en GHCi:
--   ghci test/GeometrySpec.hs
--   runGeometryTests
--
-- O compilar y ejecutar directamente:
--   ghc -o test_geometry test/GeometrySpec.hs src/Domain.hs src/Geometry.hs
--   test_geometry

module GeometrySpec where

import Domain
import Geometry
import Control.Monad (when)

-- | Comprueba si dos Float son aproximadamente iguales (tolerancia 0.001).
aproxEq :: Float -> Float -> Bool
aproxEq a b = abs (a - b) < 0.001

-- | Resultado de una prueba individual.
data TestResult = TestResult
  { testNombre :: String
  , testPasa   :: Bool
  , testEsperado :: String
  , testObtenido :: String
  } deriving (Show)

-- | Casos de prueba para distanciaEuclidiana.
-- Cada tupla: (nombre, vector1, vector2, esperado)
casosDistanciaEuclidiana :: [(String, Vector, Vector, Float)]
casosDistanciaEuclidiana =
  [ ( "mismo vector debe devolver 0"
    , [1.0, 2.0, 3.0]
    , [1.0, 2.0, 3.0]
    , 0.0
    )
  , ( "vectores 3-4-5 deben devolver 5.0"
    , [1.0, 2.0]
    , [4.0, 6.0]
    , 5.0
    )
  , ( "distancia en 1 dimensión"
    , [0.0]
    , [5.0]
    , 5.0
    )
  , ( "vectores con valores negativos"
    , [-1.0, -2.0]
    , [1.0, 2.0]
    , sqrt 20.0  -- sqrt((-2)^2 + (-4)^2) = sqrt(4+16) = sqrt(20)
    )
  , ( "vector n-dimensional"
    , [1.0, 2.0, 3.0, 4.0, 5.0]
    , [1.0, 2.0, 3.0, 4.0, 5.0]
    , 0.0
    )
  ]

-- | Ejecuta una prueba individual de distanciaEuclidiana.
ejecutarTestDistanciaEuclidiana :: (String, Vector, Vector, Float) -> IO TestResult
ejecutarTestDistanciaEuclidiana (nombre, v1, v2, esperado) = do
  let obtenido = distanciaEuclidiana v1 v2
  let pasa = aproxEq obtenido esperado
  return TestResult
    { testNombre = nombre
    , testPasa = pasa
    , testEsperado = show esperado
    , testObtenido = show obtenido
    }

-- | Casos de prueba para distanciaMuestra.
-- Cada tupla: (nombre, vectorObjetivo, muestra, distanciaEsperada)
casosDistanciaMuestra :: [(String, Vector, Muestra, Float)]
casosDistanciaMuestra =
  [ ( "distancia a sí misma es 0"
    , [5.1, 3.5, 1.4, 0.2]
    , Muestra 1 [5.1, 3.5, 1.4, 0.2] "Iris-setosa"
    , 0.0
    )
  , ( "distancia entre dos muestras diferentes"
    , [1.0, 1.0]
    , Muestra 2 [4.0, 5.0] "Iris-versicolor"
    , 5.0  -- sqrt(3^2 + 4^2) = 5
    )
  , ( "vecino conserva la muestra asociada"
    , [0.0, 0.0]
    , Muestra 42 [3.0, 4.0] "Iris-virginica"
    , 5.0
    )
  ]

-- | Ejecuta una prueba individual de distanciaMuestra.
ejecutarTestDistanciaMuestra :: (String, Vector, Muestra, Float) -> IO TestResult
ejecutarTestDistanciaMuestra (nombre, objetivo, muestra, esperado) = do
  let vecino = distanciaMuestra objetivo muestra
  let obtenido = distanciaCalculada vecino
  let muestraOK = muestraAsociada vecino == muestra
  let pasa = aproxEq obtenido esperado && muestraOK
  return TestResult
    { testNombre = nombre
    , testPasa = pasa
    , testEsperado = show esperado ++ " y muestra asociada correcta"
    , testObtenido = show obtenido ++ " y muestra asociada: " ++ show (etiqueta (muestraAsociada vecino))
    }

-- | Ejecuta todas las pruebas de distanciaEuclidiana.
runDistanciaEuclidianaTests :: IO [TestResult]
runDistanciaEuclidianaTests = do
  putStrLn "=== Pruebas de distanciaEuclidiana ==="
  mapM ejecutarTestDistanciaEuclidiana casosDistanciaEuclidiana >>= \resultados -> do
    mapM_ imprimirResultado resultados
    return resultados

-- | Ejecuta todas las pruebas de distanciaMuestra.
runDistanciaMuestraTests :: IO [TestResult]
runDistanciaMuestraTests = do
  putStrLn "=== Pruebas de distanciaMuestra ==="
  mapM ejecutarTestDistanciaMuestra casosDistanciaMuestra >>= \resultados -> do
    mapM_ imprimirResultado resultados
    return resultados

-- | Imprime el resultado de una prueba.
imprimirResultado :: TestResult -> IO ()
imprimirResultado r = do
  let estado = if testPasa r then "PASS" else "FAIL"
  putStrLn (estado ++ " | " ++ testNombre r)
  when (not (testPasa r)) $ do
    putStrLn ("  Esperado: " ++ testEsperado r)
    putStrLn ("  Obtenido: " ++ testObtenido r)

-- | Ejecuta todas las pruebas del módulo Geometry.
runGeometryTests :: IO ()
runGeometryTests = do
  putStrLn ">>> Ejecutando pruebas de Geometry.hs"
  putStrLn ""
  res1 <- runDistanciaEuclidianaTests
  putStrLn ""
  res2 <- runDistanciaMuestraTests
  putStrLn ""
  let total = length res1 + length res2
  let pasadas = length (filter testPasa (res1 ++ res2))
  let fallidas = total - pasadas
  putStrLn (">>> Resultado: " ++ show pasadas ++ "/" ++ show total ++ " pruebas pasadas")
  if fallidas == 0
    then putStrLn ">>> ¡Todas las pruebas pasaron!"
    else putStrLn (">>> ATENCIÓN: " ++ show fallidas ++ " prueba(s) fallaron.")
