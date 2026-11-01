# Macal

Macal (**ma**trix **cal**culation) extends IMP with
matrices and batches of matrices as first-class values, with operators
modelled on NumPy.

The interpreter is written in Haskell.

## Status

| Part | Status |
|---|---|
| Abstract syntax (`src/Syntax.hs`) | Done |
| Evaluator (`src/Eval.hs`) | Done |
| Example programs as Haskell syntax trees (`src/examples.hs`) | Done |
| Parser for concrete syntax (`src/Parser.hs`) | Not started |
| Command-line entry point (`src/Main.hs`) | Not started |
| Static shape checking | Planned |
| Floating-point matrices | Planned |

Until the parser is written, programs are written directly as abstract
syntax trees in Haskell and run in GHCi.

## Requirements

- GHC (tested with GHC 9.10.3). No extra packages are needed.

## Running the examples

From the repository root:

```
ghci -isrc src/examples.hs
```

Then run a program on some inputs:

```haskell
result (exec fact (input [VNum 5]))       -- VNum 120
result (exec matFib (input [VNum 10]))    -- VNum 55
```

To see the first 15 results of a program:

```haskell
take 15 (map (\n -> result (exec fib (input [VNum n]))) [0..])
```

## Input and output convention

- **Input:** `input [VNum a, VNum b, ...]` puts the inputs into locations
  `Loc 0`, `Loc 1`, ... in order. Every other location starts as `VNum 0`.
- **Output:** `result` returns the value stored in `Loc 0` when the
  program finishes.

## Example programs

| Program | Input | Output | Notes |
|---|---|---|---|
| `add` | m, n | m + n | |
| `half` | n | ⌊n/2⌋ | Repeated subtraction, no division |
| `fact` | n | n! | 0! = 1 |
| `fib` | n | Fₙ | Loop that adds the previous two terms |
| `matFib` | n | Fₙ | Multiplies by `[[1,1],[1,0]]` n times and reads entry `[0,1]` |

`matFib` is the example that shows off Macal's matrix features: matrix
literals, `@`, indexing, and variables that hold matrices. To see the
matrix it builds:

```haskell
exec matFib (input [VNum 10]) (Loc 1)     -- VMat [[89,55],[55,34]]
```

## Overview

Macal keeps all of IMP: assignment, sequencing, `if`, `while`, and
boolean expressions. It adds the following expressions.

| Concrete syntax (planned) | Abstract syntax | Meaning |
|---|---|---|
| `[[1,2],[3,4]]` | `CMat [[Cal]]` | Matrix literal. Entries can be expressions. |
| `[A, B, C]` | `CList [Cal]` | Batch: a list of matrices of the same shape |
| `A + B`, `A - B`, `A * B` | `CPlus`, `CSub`, `CMult` | Element-wise, like NumPy. Works on number with number, matrix with matrix, and number with matrix. |
| `A @ B` | `CMatMul` | Linear-algebra matrix product |
| `M[i,j]` | `CIndex` | Entry in row i, column j (0-based) |
| `batch[k]` | `CGet` | The k-th matrix in a batch (0-based) |
| `len(batch)` | `CLen` | Number of matrices in a batch |

Values are numbers (`VNum`), matrices (`VMat`) and batches (`VList`).

## Precision and limitations

- Numbers are Haskell `Integer`, so they do not overflow (for example,
  `matFib` on 100 gives the exact 21-digit result).
- Shapes are not checked yet. Adding or multiplying matrices whose shapes
  do not match can give a wrong result instead of an error, because
  `zipWith` silently drops the extra entries.
- An index out of range causes a Haskell runtime error.

## Repository layout

```
macal/
├── README.md
├── src/
│   ├── Syntax.hs     -- abstract syntax and value types
│   ├── Eval.hs       -- evaluator (big-step semantics)
│   ├── examples.hs   -- example programs
│   ├── Parser.hs     -- parser (not started)
│   └── Main.hs       -- command-line entry point (not started)
├── examples/         -- example programs in concrete syntax (for the parser)
└── report/
```
