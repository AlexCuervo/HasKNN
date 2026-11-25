# HasKNN — Clasificador k-NN en Haskell

Proyecto final de Programación Declarativa (Grupo C311).

## Estructura

```
HasKNN/
├── src/
│   ├── Domain.hs        # Tipos del dominio (ADTs y records)
│   ├── Geometry.hs      # Distancia euclidiana y distancia muestra-vector
│   ├── Knn.hs           # Algoritmo k-NN y votación por mayoría
│   ├── DataAccess.hs    # Parseo CSV y división train/test
│   ├── Evaluation.hs    # Métricas de evaluación (accuracy)
│   └── Main.hs          # Punto de entrada CLI (IO)
├── data/
│   └── iris.csv         # Dataset de ejemplo (Iris)
├── test/
│   └── MainSpec.hs      # Pruebas
├── doc.md               # Especificación técnica
└── README.md            # Este archivo
```

## Cómo compilar y ejecutar

```bash
ghc -o hasknn src/Main.hs src/Domain.hs src/Geometry.hs src/Knn.hs src/DataAccess.hs src/Evaluation.hs
./hasknn
```

O bien cargar en GHCi:

```bash
ghci src/Domain.hs
```

## Stack

- Haskell (Haskell2010 / GHC ≥ 8.10)
- Solo librería `base` (`Data.List`, `Data.Ord`, `System.IO`)
- Sin librerías externas de ML ni parsing
