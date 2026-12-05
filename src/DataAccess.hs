-- | Acceso a datos: parseo de CSV y división train/test.
-- Dependencias: Domain, Data.List, Data.Ord.
-- Implementado Día 4: parsearCSV y dividirDataset.
-- Día 5: barajarDeterminista y dividirDatasetConBarajo (LCG, sin System.Random).

module DataAccess where

import Domain
import Data.List (sortBy)
import Data.Ord (comparing)

-- | Estado del generador congruencial lineal (LCG).
data LCGState = LCGState { seed :: Int }

-- | Avanza un paso del LCG y devuelve un Float en [0,1) junto con el nuevo estado.
-- Parámetros: a = 1103515245, c = 12345, m = 2^31 (glibc / POSIX LCG).
lcgNext :: LCGState -> (Float, LCGState)
lcgNext (LCGState s) =
  let s' = (a * s + c) `mod` m
  in (fromIntegral s' / fromIntegral m, LCGState s')
  where
    a = 1103515245
    c = 12345
    m :: Int
    m = 2 ^ (31 :: Int)

-- | Genera una lista infinita de Floats en [0,1) a partir de un estado LCG inicial.
lcgRandoms :: LCGState -> [Float]
lcgRandoms estado =
  let (valor, estadoSiguiente) = lcgNext estado
  in valor : lcgRandoms estadoSiguiente

-- | Parsea un string CSV en una lista de Muestra.
-- Formato esperado: atributo_1,...,atributo_n,etiqueta
-- Asigna idMuestra incremental (1, 2, 3, ...) a cada fila.
-- Ignora líneas vacías.
parsearCSV :: String -> [Muestra]
parsearCSV contenido =
  zipWith (\id linea -> construirMuestra id linea) [1..] (lineasValidas lineasContenido)
  where
    lineasContenido = lines contenido
    lineasValidas = filter (not . null . dropWhile (== ' '))

    construirMuestra :: Int -> String -> Muestra
    construirMuestra id linea =
      let tokens = splitComma linea
          (numericos, etiquetaStr) = separarUltimo tokens
          vector = map leerFloat numericos
      in Muestra id vector etiquetaStr

    -- Divide una línea por comas, devolviendo una lista de Strings.
    splitComma :: String -> [String]
    splitComma [] = []
    splitComma s =
      case break (== ',') s of
        (token, "") -> [token]
        (token, _:resto) -> token : splitComma resto

    -- Separa la lista de tokens en (todos menos el último, último).
    separarUltimo :: [String] -> ([String], String)
    separarUltimo [] = ([], "")
    separarUltimo [x] = ([], x)
    separarUltimo (x:xs) =
      let (inicial, ultimo) = separarUltimo xs
      in (x : inicial, ultimo)

    -- Convierte un String a Float. Asume formato válido.
    leerFloat :: String -> Float
    leerFloat = read

-- | Divide el dataset en entrenamiento y prueba según una proporción.
-- La proporción se aplica sobre la longitud total mediante splitAt,
-- manteniendo el orden original (división inmutable).
dividirDataset :: Float -> [Muestra] -> ([Muestra], [Muestra])
dividirDataset proporcion dataset =
  splitAt indiceCorte dataset
  where
    longitud = length dataset
    indiceCorte = floor (proporcion * fromIntegral longitud)

-- | Baraja una lista de forma determinista usando una semilla Int y un LCG.
-- Empareja cada elemento con un número aleatorio generado por el LCG,
-- ordena por ese número y extrae los elementos. Misma semilla = mismo resultado.
-- Es pura y genérica: funciona con cualquier tipo [a].
barajarDeterminista :: Int -> [a] -> [a]
barajarDeterminista semilla lista =
  map snd (sortBy (comparing fst) (zip aleatorios lista))
  where
    n = length lista
    aleatorios = take n (lcgRandoms (LCGState semilla))

-- | Divide el dataset en entrenamiento y prueba tras barajarlo determinísticamente.
-- Primero baraja con la semilla dada, luego divide con la proporción dada.
-- Es pura.
dividirDatasetConBarajo :: Int -> Float -> [Muestra] -> ([Muestra], [Muestra])
dividirDatasetConBarajo semilla proporcion dataset =
  dividirDataset proporcion (barajarDeterminista semilla dataset)
