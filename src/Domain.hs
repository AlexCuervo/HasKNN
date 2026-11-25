-- | Tipos de dominio para el clasificador k-NN en Haskell.
-- Módulo puro: solo define Algebraic Data Types y registros del dominio.
-- No tiene dependencias de otros módulos del proyecto.

module Domain where

-- | Vector de características n-dimensionales ([Float]).
type Vector = [Float]

-- | Etiqueta categórica (clase) representada como texto.
type Etiqueta = String

-- | Muestra de entrenamiento o prueba.
data Muestra = Muestra
  { idMuestra     :: Int
  , caracteristicas :: Vector
  , etiqueta      :: Etiqueta
  } deriving (Show, Eq)

-- | Vecino: vincula una muestra evaluada con la distancia calculada.
data Vecino = Vecino
  { muestraAsociada :: Muestra
  , distanciaCalculada :: Float
  } deriving (Show, Eq)

-- | Resultado de evaluación del modelo (métricas cuantitativas).
data ResultadoEvaluacion = ResultadoEvaluacion
  { totalMuestras :: Int
  , aciertos      :: Int
  , precision     :: Float
  } deriving (Show, Eq)
