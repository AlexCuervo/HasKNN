-- | Acceso a datos: parseo de CSV y división train/test.
-- Dependencias: Domain.
-- Implementado Día 4: parsearCSV y dividirDataset.

module DataAccess where

import Domain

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
