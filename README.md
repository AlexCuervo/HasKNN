# HasKNN — k-NN Classifier in Haskell

HasKNN is a supervised **k-Nearest Neighbors (k-NN)** classifier implemented in a **purely declarative** way in Haskell, without external machine learning or third-party parsing libraries. The entire calculation engine (geometry, algorithm, voting, evaluation, and CSV parsing) is **pure, immutable, and deterministic**; only the input/output layer (`src/Main.hs`) performs IO operations.

The program reads a CSV file with labeled samples, splits the dataset into training (80%) and testing (20%), classifies each test sample against the training set using the k-NN algorithm with Euclidean distance, and prints an accuracy report to the console.

---

## 1. What is k-NN (k-Nearest Neighbors)

**k-NN** is a simple and intuitive supervised learning algorithm, used for classification (and also for regression). Its central idea is:

> "Tell me who you hang out with and I'll tell you who you are."

To classify a new point (unknown), the algorithm:

1. Calculates the distance from the new point to **all** points in the labeled training set.
2. Sorts those points by distance from smallest to largest.
3. Selects the **k** nearest neighbors (the first k from the sorted list).
4. Performs a **majority vote**: the class that appears most frequently among those k neighbors is assigned to the new point.

This project uses **Euclidean distance** as the proximity metric and **simple majority vote** (the most frequent label wins; in case of a tie, the larger group is chosen after sorting alphabetically).

**Advantages:** no costly training phase (it is "lazy" or *instance-based* learning), easy to understand, and works well on small, low-dimensional datasets.

**Limitations:** classification cost grows linearly with training set size, sensitive to feature scale and choice of k, and does not work well with many dimensions or highly imbalanced classes.

---

## 2. What the program does (step-by-step flow)

When running `hasknn.exe`, the program follows this flow:

1. **Requests data from console:** asks for the CSV file path and the integer value of `k`.
2. **Reads the file:** reads the CSV content using `readFile` (only in `Main.hs`).
3. **Parses the data:** converts each CSV line (`attribute_1,...,attribute_n,label`) into a `Muestra` structure with its feature vector and label (`parsearCSV` in `DataAccess.hs`).
4. **Splits the dataset:** separates samples into a training set (80%) and a test set (20%) immutably (`dividirDataset` in `DataAccess.hs`).
5. **Classifies each test sample:** for each element in the test set, finds the k nearest neighbors in the training set (`obtenerKVecinos` in `Knn.hs`) and votes the majority class (`votacionMayoria` in `Knn.hs`), via `clasificar`.
6. **Evaluates the model:** compares the predicted label with the actual label of each test sample and calculates the percentage of hits (*accuracy*) (`evaluarModelo` in `Evaluation.hs`).
7. **Prints the report:** displays the total number of samples tested, hits, and accuracy percentage on console.

All calculation (steps 3 to 6) is **pure**: same input, always same output, without side effects or mutable state.

---

## 3. Architecture and design patterns implemented

HasKNN strictly follows the postulates of functional declarative programming. These are the key design decisions:

### 3.1 Layered architecture with unidirectional dependencies

Modules are organized in layers and dependencies flow in a single direction, from low-level layers to the input layer:

```
Main.hs  (IO, presentation layer)
    ↑
Evaluation.hs  (metrics)
    ↑
Knn.hs         (k-NN algorithm and voting)
    ↑
Geometry.hs    (Euclidean distance)
    ↑
Domain.hs      (domain types: ADTs and records)
```

There are never circular dependencies nor a low-level module importing a high-level one. This makes the code easy to understand, test, and maintain.

### 3.2 Separation of IO and pure calculation

Only **`src/Main.hs`** does IO (`getLine`, `putStrLn`, `readFile`). All other modules (`Domain`, `Geometry`, `Knn`, `DataAccess`, `Evaluation`) are **pure**: their functions receive data and return results without reading files, writing to console, or modifying state. This is known as *functional core, imperative shell*.

### 3.3 Immutability

There is no mutable state in the program. No `IORef`, `ST`, `State`, or destructive assignments are used. Each data transformation produces a new structure instead of modifying the existing one. Lists are processed using recursion and higher-order functions, not loops with mutable counters.

### 3.4 Referential transparency

All calculation engine functions are **pure and deterministic**: given the same input, they always return the same output, without depending on external state nor generating side effects. This allows reasoning about code by substitution and greatly facilitates unit testing.

### 3.5 Algebraic Data Types (ADTs) and records

The domain is modeled with algebraic types and records in `src/Domain.hs`:

* `type Vector = [Float]` — n-dimensional feature vector.
* `type Etiqueta = String` — categorical class.
* `data Muestra = Muestra { idMuestra :: Int, caracteristicas :: Vector, etiqueta :: Etiqueta }`
* `data Vecino = Vecino { muestraAsociada :: Muestra, distanciaCalculada :: Float }`
* `data ResultadoEvaluacion = ResultadoEvaluacion { totalMuestras :: Int, aciertos :: Int, precision :: Float }`

This makes the code self-documenting and avoids the use of unnamed tuples or loose primitive types (*primitive obsession*).

### 3.6 Higher-order functions

Vector calculation and data aggregation employ functional combinators from the standard `base` library:

* `map` — transform lists (parsing, extracting labels).
* `zipWith` — compute squared differences between two vectors for Euclidean distance.
* `filter` — select elements that meet a condition.
* `foldr` / `foldl'` — fold lists to sum squares or count hits.
* `sortOn` — sort neighbors by distance.
* `group` — group identical labels for voting.
* `maximumBy (comparing length)` — select the largest group (majority class).

### 3.7 Lazy evaluation

Extracting the k nearest neighbors is implemented as:

```haskell
take k . sortOn distanciaCalculada
```

Thanks to Haskell's lazy evaluation, `sortOn` sorts the list and `take k` only consumes the first k elements. The engine does not need to fully sort nor compute more than strictly necessary to obtain the k nearest neighbors.

### 3.8 Independent modules with single responsibility (Single Responsibility)

Each module has a clear and well-delimited responsibility:

| Module | Responsibility |
|--------|-----------------|
| `Domain.hs` | Domain types (ADTs and records): `Vector`, `Etiqueta`, `Muestra`, `Vecino`, `ResultadoEvaluacion`. |
| `Geometry.hs` | Euclidean distance and sample–distance association (`distanciaEuclidiana`, `distanciaMuestra`). |
| `Knn.hs` | k-NN algorithm and majority vote (`obtenerKVecinos`, `votacionMayoria`, `clasificar`). |
| `DataAccess.hs` | CSV parsing and train/test split (`parsearCSV`, `dividirDataset`). |
| `Evaluation.hs` | Evaluation metrics (*accuracy*) (`evaluarModelo`). |
| `Main.hs` | CLI entry point: IO and flow orchestration. |

---

## 4. Folder structure

```
HasKNN/
├── data/
│   └── iris.csv          # Example dataset (Iris, 123 rows)
├── src/
│   ├── Domain.hs         # Domain types (ADTs and records)
│   ├── Geometry.hs       # Euclidean distance
│   ├── Knn.hs            # k-NN algorithm and majority vote
│   ├── DataAccess.hs     # CSV parsing and train/test split
│   ├── Evaluation.hs     # Evaluation metrics (accuracy)
│   └── Main.hs           # CLI entry point (IO)
├── test/
│   ├── GeometrySpec.hs
│   ├── KnnSpec.hs
│   ├── DataAccessSpec.hs
│   ├── EvaluationSpec.hs
│   └── MainSpec.hs       # Automatic tests (PASS/FAIL on console)         # Initial project proposal
├── .gitignore            # Files ignored by Git
└── README.md             # This file
```

**Files generated at compile time (ignored by `.gitignore`):**
`*.o`, `*.hi`, `*.exe`, `hasknn.exe`, `dist/`, `build/`, `.ghc.environment.*`

---

## 5. Technology stack

| Component | Specification |
|-----------|---------------|
| Language | Haskell 2010 |
| Compiler | GHC ≥ 8.10 (or GHCi as interpreter) |
| Libraries | Only `base` (`Data.List`, `Data.Ord`, `System.IO`) |
| External dependencies | None (no ML libraries, nor third-party parsing) |
| Tested operating system | Windows (PowerShell) |
| Dataset format | CSV: `attribute_1,...,attribute_n,label` |

---

## 6. How to run the project from scratch (Windows / PowerShell)

Follow these steps in order. All commands are executed in **PowerShell**.

### 6a. Prerequisites: install GHC / GHCup

HasKNN needs the **GHC** (Glasgow Haskell Compiler) compiler. The recommended way to install it on Windows is via **GHCup**, the official Haskell installer.

1. Download GHCup from: https://www.haskell.org/ghcup/
2. Run the installer and choose to install **GHC** (version 8.10 or higher, latest stable recommended).
3. By default, GHCup installs tools in `C:\ghcup\bin\` (confirmed in this environment).

Verify that GHC is installed:

```powershell
ghc --version
```

If the command is not recognized, GHC is not in your PATH (see step 6c).

### 6b. Clone or copy the repository

Copy the `HasKNN/` folder to your machine or clone the repository if versioned. Navigate to the project root (the folder containing `src/`, `test/`, `data/`, `doc.md`, and this `README.md`):

```powershell
cd C:\cuervo\UNI\PROJECTS\Declarative\HasKNN
```

### 6c. Add GHC to PATH

In each PowerShell session (or permanently in system environment variables), add the GHC folder to PATH:

```powershell
$env:PATH += ";C:\ghcup\bin"
```

Verify that GHC is visible:

```powershell
ghc --version
```

You should see something like `The Glorious Glasgow Haskell Compilation System, version X.X.X`.

### 6d. Compile with ghc

From the project root, compile all `src/` modules into a single executable:

```powershell
ghc -o hasknn.exe src/Main.hs src/Domain.hs src/Geometry.hs src/Knn.hs src/DataAccess.hs src/Evaluation.hs
```

This generates the `hasknn.exe` file in the current folder (project root). Intermediate files `*.o` and `*.hi` are also generated but are ignored by `.gitignore`.

> Note: the order of source files in the command line does not affect the result; GHC resolves modules by their `module` declarations.

### 6e. Run hasknn.exe

From PowerShell, run the compiled executable:

```powershell
.\hasknn.exe
```

The program will request two data items from console:

1. **CSV file path:** for example `data/iris.csv`
2. **Value of k:** for example `3`

### 6f. Input and output example

User input (what you type in console):

```
CSV file path: data/iris.csv
Value of k: 3
```

Typical program output:

```
=== HasKNN - k-NN Classifier ===
CSV file path: data/iris.csv
Value of k: 3
--- Evaluation report ---
Total samples tested: 30
Hits: 27
Accuracy: 90.0%
```

> Exact hit and accuracy values may vary according to the 80/20 dataset split (the row order in `iris.csv` influences the separation between training and testing).

---

## 7. How to run tests

Tests live in the `test/` folder and are written as autonomous Haskell modules that print `PASS` or `FAIL` results to console. Each spec imports modules from `src/`.

### Option A: run with GHCi

From the project root, in PowerShell:

```powershell
$env:PATH += ";C:\ghcup\bin"
ghci test/MainSpec.hs
```

Inside the GHCi interpreter, run:

```haskell
runMainTests
```

### Option B: compile and run each spec

Compile the spec together with `src/` modules:

```powershell
ghc -o test.exe test/MainSpec.hs src/Domain.hs src/Geometry.hs src/Knn.hs src/DataAccess.hs src/Evaluation.hs
.\test.exe
```

Repeat for each spec (`GeometrySpec.hs`, `KnnSpec.hs`, `DataAccessSpec.hs`, `EvaluationSpec.hs`), substituting the entry module in the `ghc` command.

---

## 8. Declarative concepts verification matrix

The following matrix is extracted from section 4 of `doc.md` (Technical Specification and Software Architecture) and verifies that each declarative programming concept has its counterpart in the implemented design.

| Declarative Concept | Status | Implemented design element |
|---------------------|--------|----------------------------|
| **Algebraic Data Types (ADTs)** | ✅ Met | `Muestra`, `Vecino`, and `ResultadoEvaluacion` types defined as `data` with records in `src/Domain.hs` |
| **Higher-Order Functions** | ✅ Met | `map`, `zipWith`, `filter`, `foldr`/`foldl'` used in `Geometry.hs`, `Knn.hs`, `DataAccess.hs`, and `Evaluation.hs` |
| **Lazy Evaluation** | ✅ Met | Composition `take k . sortOn distanciaCalculada` in `obtenerKVecinos` (`src/Knn.hs`) |
| **Referential Transparency** | ✅ Met | Pure calculation engine; only `src/Main.hs` performs IO |

---

## 9. Known risks and limitations

1. **Deterministic 80/20 split:** `dividirDataset` takes the first rows as training and the last rows as testing, without random shuffle. If the dataset is sorted by class, the test set may not be representative and accuracy may vary greatly between executions.

2. **Fixed k per execution:** the k value is requested from the user on each execution. There is no cross-validation nor automatic optimal k selection.

3. **Sensitivity to k:** small k values make the model sensitive to noise; large values may overly smooth class boundaries. No automatic tuning.

4. **No feature scaling:** Euclidean distance treats all features with the same weight. If one feature has a much larger numeric range than another, it will dominate the distance. No normalization or standardization.

5. **Basic error handling:** `read kStr` throws an exception if the user enters a non-numeric value for k, and `readFile` fails if the CSV path does not exist. The program does not catch these errors with friendly messages.

6. **Dataset limited to 123 rows:** `data/iris.csv` contains 123 rows from the Iris dataset, so the test set (20%) is small and accuracy has high variance.

7. **Classification only:** the program implements categorical classification; it does not support regression nor per-class probabilities.

8. **Platform:** execution instructions are oriented to Windows/PowerShell. On Linux or macOS steps are equivalent but `.exe` is omitted and path separator is `/`.

---

*Documentation generated for the HasKNN project.*