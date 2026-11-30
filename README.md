# MACAL

**MACAL** (**ma**trix **cal**culation) is a minimalist imperative programming language that unifies scalars, two-dimensional matrices, and dual numbers as first-class concepts for matrix computation and forward-mode automatic differentiation. The interpreter is implemented in Haskell, supporting both concrete syntax programs (`.mx` files via the CLI) and direct AST execution in GHCi.

📄 **Full report** (formal syntax, operational semantics, implementation): [docs/MACAL-report.pdf](docs/MACAL-report.pdf)

> **Note on AI Assistance & Troubleshooting:** This `README.md`, `src/Parser.hs`, and `src/Main.hs` were generated with AI assistance, and the AI-generated `Parser.hs` and `Main.hs` were subsequently debugged and refined by me through troubleshooting so that they conform to **MACAL** grammar rules, fixed `x<n>` location mapping, and CLI argument handling.

## Requirements

- GHC (tested with GHC 9.10.3). No extra packages are required.

## Building and Running

### Command-Line Interface (`src/Main.hs`)

Compile the executable from the repository root:

```bat
ghc -O2 -isrc src/Main.hs -o macal
```

Run a `.mx` program with integer and/or matrix literal arguments:

```bat
.\macal.exe examples/matfib.mx 6
.\macal.exe examples/polyderivative.mx "[[1,3],[2,2],[3,1],[4,0]]" 2 4
```

### GHCi (`src/Examples.hs`)

Load the examples module directly in GHCi:

```bat
ghci -isrc src/Examples.hs
```

Run programs or inspect expressions directly:

```haskell
result (exec fact (input [VNum 5]))       -- VNum 120
result (exec matFib (input [VNum 10]))    -- VNum 55
take 15 (map (\n -> result (exec fib (input [VNum n]))) [0..])
result (exec housePricePred (input [VMat [[80,2,3,10],[120,3,4,5],[60,1,2,30]]]))
-- VMat [[335],[490],[210]]

evCal initialState (CPrimal  (CMult (CPlus (CNum 3) CEps) (CPlus (CNum 3) CEps)))   -- VNum 9
evCal initialState (CTangent (CMult (CPlus (CNum 3) CEps) (CPlus (CNum 3) CEps)))   -- VNum 6
```

## Input and Output Convention

- **Input:** `input [v0, v1, ...]` (and CLI arguments in order) initializes locations `Loc 0`, `Loc 1`, ... in sequence, with all remaining locations defaulting to `VNum 0`. In concrete syntax, `x0`, `x1`, ... map to fixed locations `Loc 0`, `Loc 1`, ..., while other variable names are allocated to available locations without colliding with fixed `x<n>` slots.
- **Output:** `result` returns the value stored in `Loc 0` upon program completion.

## Language Overview

**MACAL** provides assignment, sequencing, conditionals, loops, and boolean expressions alongside matrix and dual-number constructs:

| Concrete Syntax | Abstract Syntax | Meaning |
|---|---|---|
| `[[1,2],[3,4]]` | `CMat [[Cal]]` | Matrix literal with expression entries (rows must have uniform length) |
| `A + B`, `A - B`, `A * B` | `CPlus`, `CSub`, `CMult` | Element-wise operations (NumPy-style): number-number, same-shape matrix-matrix, or number-matrix |
| `A @ B` | `CMatMul` | Matrix multiplication |
| `M[i,j]` | `CIndex` | Element at row `i`, column `j` (0-based) |
| `eps` | `CEps` | Dual number $0 + 1\varepsilon$ with $\varepsilon^2 = 0$ |
| `tangent(e)` | `CTangent` | Extracts the $\varepsilon$ component (derivative) of a dual number |
| `primal(e)` | `CPrimal` | Extracts the real component (value) of a dual number |
