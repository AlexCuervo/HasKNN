-- | Pruebas unitarias para DataAccess.hs (Día 4).
-- Cobertura del 100% de parsearCSV y dividirDataset.
-- Ejecutar en GHCi:
--   ghci test/DataAccessSpec.hs src/Domain.hs src/DataAccess.hs
--   runDataAccessTests
--
-- O compilar y ejecutar directamente:
--   ghc -o test_dataaccess test/DataAccessSpec.hs src/Domain.hs src/DataAccess.hs
--   test_dataaccess

module DataAccessSpec where

import Domain
import DataAccess (barajarDeterminista, dividirDataset, parsearCSV)
import Control.Monad (when)
import Data.List (sort)

-- | Resultado de una prueba individual.
data TestResult = TestResult
  { testNombre   :: String
  , testPasa     :: Bool
  , testEsperado :: String
  , testObtenido :: String
  } deriving (Show)

-- ============================================================
-- PARSEARCSV
-- ============================================================

-- | Casos de prueba para parsearCSV.
-- Cada tupla: (nombre, contenidoCSV, numeroEsperadoDeMuestras, idPrimera, etiquetaPrimera)
casosParsearCSV :: [(String, String, Int, Int, String)]
casosParsearCSV =
  [ ( "una sola fila se parsea correctamente"
    , "5.1,3.5,1.4,0.2,Iris-setosa"
    , 1
    , 1
    , "Iris-setosa"
    )
  , ( "múltiples filas con ids incrementales"
    , "5.1,3.5,1.4,0.2,Iris-setosa\n4.9,3.0,1.4,0.2,Iris-setosa\n7.0,3.2,4.7,1.4,Iris-versicolor"
    , 3
    , 1
    , "Iris-setosa"
    )
  , ( "líneas vacías son ignoradas"
    , "5.1,3.5,1.4,0.2,Iris-setosa\n\n4.9,3.0,1.4,0.2,Iris-setosa\n"
    , 2
    , 1
    , "Iris-setosa"
    )
  , ( "string vacío devuelve lista vacía"
    , ""
    , 0
    , 0
    , ""
    )
  , ( "solo líneas vacías devuelve lista vacía"
    , "\n\n\n"
    , 0
    , 0
    , ""
    )
  ]

-- | Ejecuta una prueba individual de parsearCSV (conteo + id + etiqueta).
ejecutarTestParsearCSV :: (String, String, Int, Int, String) -> IO TestResult
ejecutarTestParsearCSV (nombre, csv, esperadoCount, esperadoIdPrimero, esperadoEtiquetaPrimera) = do
  let muestras = parsearCSV csv
  let obtenidoCount = length muestras
  let countOk = obtenidoCount == esperadoCount
  let idOk = if null muestras then True else idMuestra (head muestras) == esperadoIdPrimero
  let etiquetaOk = if null muestras then True else etiqueta (head muestras) == esperadoEtiquetaPrimera
  let pasa = countOk && idOk && etiquetaOk
  return TestResult
    { testNombre = nombre
    , testPasa = pasa
    , testEsperado = show esperadoCount ++ " muestras, id=" ++ show esperadoIdPrimero ++ ", etiqueta=" ++ esperadoEtiquetaPrimera
    , testObtenido = show obtenidoCount ++ " muestras, id=" ++ (if null muestras then "N/A" else show (idMuestra (head muestras))) ++ ", etiqueta=" ++ (if null muestras then "N/A" else etiqueta (head muestras))
    }

-- | Prueba: parsearCSV parsea correctamente las características numéricas como Vector.
testParsearVector :: IO TestResult
testParsearVector = do
  let csv = "5.1,3.5,1.4,0.2,Iris-setosa"
  let muestras = parsearCSV csv
  let m = head muestras
  let vectorEsperado = [5.1, 3.5, 1.4, 0.2]
  let pasa = caracteristicas m == vectorEsperado
  return TestResult
    { testNombre = "parsearCSV convierte características a Vector [Float]"
    , testPasa = pasa
    , testEsperado = show vectorEsperado
    , testObtenido = show (caracteristicas m)
    }

-- | Prueba: parsearCSV con formato Iris real (3 clases).
testParsearIris :: IO TestResult
testParsearIris = do
  let csv = "5.1,3.5,1.4,0.2,Iris-setosa\n7.0,3.2,4.7,1.4,Iris-versicolor\n6.3,3.3,6.0,2.5,Iris-virginica"
  let muestras = parsearCSV csv
  let pasa = length muestras == 3
           && etiqueta (head muestras) == "Iris-setosa"
           && etiqueta (muestras !! 1) == "Iris-versicolor"
           && etiqueta (muestras !! 2) == "Iris-virginica"
           && idMuestra (muestras !! 2) == 3
           && caracteristicas (muestras !! 0) == [5.1, 3.5, 1.4, 0.2]
  return TestResult
    { testNombre = "parsearCSV con formato Iris real (3 clases)"
    , testPasa = pasa
    , testEsperado = "3 muestras: setosa, versicolor, virginica con ids 1,2,3 y vectores correctos"
    , testObtenido = show (length muestras) ++ " muestras: " ++ unwords (map etiqueta muestras) ++ " con ids " ++ show (map idMuestra muestras)
    }

-- | Prueba: ids incrementales en múltiples filas.
testIdsIncrementales :: IO TestResult
testIdsIncrementales = do
  let csv = "1.0,2.0,A\n3.0,4.0,B\n5.0,6.0,C"
  let muestras = parsearCSV csv
  let ids = map idMuestra muestras
  let pasa = ids == [1, 2, 3] && length muestras == 3
  return TestResult
    { testNombre = "parsearCSV asigna ids incrementales 1,2,3..."
    , testPasa = pasa
    , testEsperado = "[1,2,3]"
    , testObtenido = show ids
    }

-- ============================================================
-- DIVIDIRDATASET
-- ============================================================

-- | Casos de prueba para dividirDataset (longitudes).
-- Cada tupla: (nombre, proporcion, tamanoDataset, tamanoEntrenamientoEsperado, tamanoPruebaEsperado)
casosDividirDataset :: [(String, Float, Int, Int, Int)]
casosDividirDataset =
  [ ( "proporción 0.8 sobre 10 elementos"
    , 0.8
    , 10
    , 8
    , 2
    )
  , ( "proporción 0.5 sobre 6 elementos"
    , 0.5
    , 6
    , 3
    , 3
    )
  , ( "proporción 1.0 todo es entrenamiento"
    , 1.0
    , 5
    , 5
    , 0
    )
  , ( "proporción 0.0 todo es prueba"
    , 0.0
    , 5
    , 0
    , 5
    )
  , ( "dataset vacío devuelve dos listas vacías"
    , 0.8
    , 0
    , 0
    , 0
    )
  , ( "proporción 0.3 sobre 10 elementos"
    , 0.3
    , 10
    , 3
    , 7
    )
  ]

-- | Ejecuta una prueba individual de dividirDataset (longitudes).
ejecutarTestDividirDataset :: (String, Float, Int, Int, Int) -> IO TestResult
ejecutarTestDividirDataset (nombre, proporcion, tamano, esperadoTrain, esperadoTest) = do
  let dataset = [ Muestra i [1.0, 2.0] "Clase" | i <- [1..tamano] ]
  let (train, test) = dividirDataset proporcion dataset
  let obtenidoTrain = length train
  let obtenidoTest = length test
  let pasa = obtenidoTrain == esperadoTrain && obtenidoTest == esperadoTest
  return TestResult
    { testNombre = nombre
    , testPasa = pasa
    , testEsperado = "train=" ++ show esperadoTrain ++ ", test=" ++ show esperadoTest
    , testObtenido = "train=" ++ show obtenidoTrain ++ ", test=" ++ show obtenidoTest
    }

-- | Prueba: dividirDataset mantiene el orden original del dataset.
testOrdenMantenido :: IO TestResult
testOrdenMantenido = do
  let dataset = [ Muestra i [fromIntegral i, 0.0] ("C" ++ show i) | i <- [1..10] ]
  let (train, test) = dividirDataset 0.5 dataset
  let idsTrain = map idMuestra train
  let idsTest = map idMuestra test
  let ordenCorrecto = idsTrain == [1,2,3,4,5] && idsTest == [6,7,8,9,10]
  return TestResult
    { testNombre = "dividirDataset mantiene el orden original del dataset"
    , testPasa = ordenCorrecto
    , testEsperado = "train=[1..5], test=[6..10]"
    , testObtenido = "train=" ++ show idsTrain ++ ", test=" ++ show idsTest
    }

-- | Prueba: dividirDataset reparte los elementos exactos (contenido, no solo longitud).
testContenidoExactoDividir :: IO TestResult
testContenidoExactoDividir = do
  let dataset = [ Muestra i [fromIntegral i, 0.0] ("C" ++ show i) | i <- [1..10] ]
  let (train, test) = dividirDataset 0.8 dataset
  let idsTrain = map idMuestra train
  let idsTest = map idMuestra test
  -- Con 10 elementos y 0.8 => corte en 8, train = [1..8], test = [9,10]
  let pasa = idsTrain == [1,2,3,4,5,6,7,8] && idsTest == [9,10]
  return TestResult
    { testNombre = "dividirDataset reparte elementos exactos (0.8 sobre 10 => 8 train, 2 test)"
    , testPasa = pasa
    , testEsperado = "train ids=[1..8], test ids=[9,10]"
    , testObtenido = "train ids=" ++ show idsTrain ++ ", test ids=" ++ show idsTest
    }

-- ============================================================
-- BARAJARDETERMINISTA
-- ============================================================

-- | Prueba: misma semilla produce el mismo resultado (determinismo puro).
testBarajarDeterministaMismaSemilla :: IO TestResult
testBarajarDeterministaMismaSemilla = do
  let lista = [1..10]
  let r1 = barajarDeterminista 42 lista
  let r2 = barajarDeterminista 42 lista
  let pasa = r1 == r2
  return TestResult
    { testNombre = "barajarDeterminista: misma semilla produce mismo resultado"
    , testPasa = pasa
    , testEsperado = "resultados idénticos"
    , testObtenido = if pasa
                       then "iguales: " ++ show r1
                       else show r1 ++ " vs " ++ show r2
    }

-- | Prueba: semillas diferentes producen resultados diferentes (usualmente).
testBarajarDeterministaSemillaDiferente :: IO TestResult
testBarajarDeterministaSemillaDiferente = do
  let lista = [1..20]
  let r1 = barajarDeterminista 1 lista
  let r2 = barajarDeterminista 2 lista
  let pasa = r1 /= r2
  return TestResult
    { testNombre = "barajarDeterminista: semilla diferente produce resultado diferente"
    , testPasa = pasa
    , testEsperado = "resultados diferentes"
    , testObtenido = if pasa
                       then "diferentes"
                       else "iguales (improbable): " ++ show r1
    }

-- | Prueba: la longitud se preserva tras el barajado.
testBarajarDeterministaLongitud :: IO TestResult
testBarajarDeterministaLongitud = do
  let lista = [1..15]
  let resultado = barajarDeterminista 99 lista
  let pasa = length resultado == length lista
  return TestResult
    { testNombre = "barajarDeterminista: se preserva la longitud"
    , testPasa = pasa
    , testEsperado = show (length lista) ++ " elementos"
    , testObtenido = show (length resultado) ++ " elementos"
    }

-- | Prueba: todos los elementos están presentes (sin duplicados ni faltantes).
testBarajarDeterministaElementosPresentes :: IO TestResult
testBarajarDeterministaElementosPresentes = do
  let lista = [1..12]
  let resultado = barajarDeterminista 7 lista
  let pasa = sort resultado == sort lista
  return TestResult
    { testNombre = "barajarDeterminista: todos los elementos presentes (multiset igual)"
    , testPasa = pasa
    , testEsperado = "mismos elementos que la entrada"
    , testObtenido = if pasa
                       then "OK"
                       else "entrada=" ++ show (sort lista) ++ ", salida=" ++ show (sort resultado)
    }

-- ============================================================
-- RUNNERS
-- ============================================================

-- | Imprime el resultado de una prueba.
imprimirResultado :: TestResult -> IO ()
imprimirResultado r = do
  let estado = if testPasa r then "PASS" else "FAIL"
  putStrLn (estado ++ " | " ++ testNombre r)
  when (not (testPasa r)) $ do
    putStrLn ("  Esperado: " ++ testEsperado r)
    putStrLn ("  Obtenido: " ++ testObtenido r)

-- | Ejecuta todas las pruebas de parsearCSV.
runParsearCSVTests :: IO [TestResult]
runParsearCSVTests = do
  putStrLn "=== Pruebas de parsearCSV ==="
  r1 <- mapM ejecutarTestParsearCSV casosParsearCSV
  r2 <- testParsearVector
  imprimirResultado r2
  r3 <- testParsearIris
  imprimirResultado r3
  r4 <- testIdsIncrementales
  imprimirResultado r4
  mapM_ imprimirResultado r1
  return (r1 ++ [r2, r3, r4])

-- | Ejecuta todas las pruebas de dividirDataset.
runDividirDatasetTests :: IO [TestResult]
runDividirDatasetTests = do
  putStrLn "=== Pruebas de dividirDataset ==="
  r1 <- mapM ejecutarTestDividirDataset casosDividirDataset
  r2 <- testOrdenMantenido
  imprimirResultado r2
  r3 <- testContenidoExactoDividir
  imprimirResultado r3
  mapM_ imprimirResultado r1
  return (r1 ++ [r2, r3])

-- | Ejecuta todas las pruebas de barajarDeterminista.
runBarajarDeterministaTests :: IO [TestResult]
runBarajarDeterministaTests = do
  putStrLn "=== Pruebas de barajarDeterminista ==="
  r1 <- testBarajarDeterministaMismaSemilla
  imprimirResultado r1
  r2 <- testBarajarDeterministaSemillaDiferente
  imprimirResultado r2
  r3 <- testBarajarDeterministaLongitud
  imprimirResultado r3
  r4 <- testBarajarDeterministaElementosPresentes
  imprimirResultado r4
  return [r1, r2, r3, r4]

-- | Ejecuta todas las pruebas del módulo DataAccess.
runDataAccessTests :: IO ()
runDataAccessTests = do
  putStrLn ">>> Ejecutando pruebas de DataAccess.hs"
  putStrLn ""
  res1 <- runParsearCSVTests
  putStrLn ""
  res2 <- runDividirDatasetTests
  putStrLn ""
  res3 <- runBarajarDeterministaTests
  putStrLn ""
  let total = length res1 + length res2 + length res3
  let pasadas = length (filter testPasa (res1 ++ res2 ++ res3))
  let fallidas = total - pasadas
  putStrLn (">>> Resultado: " ++ show pasadas ++ "/" ++ show total ++ " pruebas pasadas")
  if fallidas == 0
    then putStrLn ">>> ¡Todas las pruebas pasaron!"
    else putStrLn (">>> ATENCIÓN: " ++ show fallidas ++ " prueba(s) fallaron.")

-- | Punto de entrada para ejecutar las pruebas como ejecutable independiente.
main :: IO ()
main = runDataAccessTests
