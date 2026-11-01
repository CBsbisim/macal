# Macal

Macal (**ma**trix **cal**culation) extends IMP with matrices as
first-class values, with operators modelled on NumPy. It also has dual
numbers, which let a program compute derivatives automatically
(forward-mode automatic differentiation).

The interpreter is written in Haskell.

## Status

| Part | Status |
|---|---|
| Abstract syntax (`src/Syntax.hs`) | Done |
| Evaluator (`src/Eval.hs`) | Done |
| Runtime shape checks for `+`, `-`, `*` and `@` | Done |
| Dual numbers (`eps`, `tangent`, `primal`) | Done |
| Example programs as Haskell syntax trees (`src/examples.hs`) | Done |
| Parser for concrete syntax (`src/Parser.hs`) | Not started |
| Command-line entry point (`src/Main.hs`) | Not started |
| Static shape checking | Optional |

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

`housePriceBatch` takes a whole matrix of data as its input:

```haskell
result (exec housePriceBatch (input [VMat [[80,2,3,10],[120,3,4,5],[60,1,2,30]]]))
-- VMat [[335],[490],[210]]
```

Dual numbers can be tried directly on expressions. This computes the
value and the derivative of x² at x = 3:

```haskell
evCal initialState (CPrimal  (CMult (CPlus (CNum 3) CEps) (CPlus (CNum 3) CEps)))   -- VNum 9
evCal initialState (CTangent (CMult (CPlus (CNum 3) CEps) (CPlus (CNum 3) CEps)))   -- VNum 6
```

## Input and output convention

- **Input:** `input [v0, v1, ...]` puts the inputs into locations
  `Loc 0`, `Loc 1`, ... in order. Every other location starts as `VNum 0`.
  The required example programs take natural numbers (`VNum n`).
  `housePriceBatch` takes a matrix (`VMat ...`).
- **Output:** `result` returns the value stored in `Loc 0` when the
  program finishes. For the required example programs this is a natural
  number (`VNum n`).

## Example programs

| Program | Input | Output | Notes |
|---|---|---|---|
| `add` | m, n | m + n | |
| `half` | n | ⌊n/2⌋ | Repeated subtraction, no division |
| `fact` | n | n! | 0! = 1 |
| `fib` | n | Fₙ | Loop that adds the previous two terms |
| `matFib` | n | Fₙ | Multiplies by `[[1,1],[1,0]]` n times and reads entry `[0,1]` |
| `housePriceBatch` | an n×4 matrix | an n×1 matrix | Predicts house prices with `X @ w + b` |

`matFib` shows off Macal's matrix features: matrix literals, `@`,
indexing, and variables that hold matrices. To see the matrix it builds:

```haskell
exec matFib (input [VNum 10]) (Loc 1)     -- VMat [[89,55],[55,34]]
```

`housePriceBatch` is a small multiple linear regression. Each row of the
input is one house: area (m²), floors, bedrooms and age (years). It
multiplies the data by fixed weights `w = (3, 10, 15, -2)` and adds a
bias `b = 50`, giving one predicted price (in £k) per house. The weights
are made up, and the program only predicts; it does not train.

An example program for dual numbers is planned.

## Overview

Macal keeps all of IMP: assignment, sequencing, `if`, `while`, and
boolean expressions. It adds the following expressions.

| Concrete syntax (planned) | Abstract syntax | Meaning |
|---|---|---|
| `[[1,2],[3,4]]` | `CMat [[Cal]]` | Matrix literal. Entries can be expressions. |
| `A + B`, `A - B`, `A * B` | `CPlus`, `CSub`, `CMult` | Element-wise, like NumPy. Works on number with number, matrix with matrix (same shape), and number with matrix. |
| `A @ B` | `CMatMul` | Linear-algebra matrix product |
| `M[i,j]` | `CIndex` | Entry in row i, column j (0-based) |
| `eps` | `CEps` | The dual number 0 + 1ε, where ε² = 0 |
| `tangent(e)` | `CTangent` | The ε part of a dual number (the derivative) |
| `primal(e)` | `CPrimal` | The ordinary part of a dual number (the value) |

Values are numbers (`VNum`), dual numbers (`VDual`) and matrices (`VMat`).

Dual numbers follow the usual rules: `(a + bε) + (c + dε) = (a + c) + (b + d)ε`
and `(a + bε)(c + dε) = ac + (ad + bc)ε`. A number `n` used with a dual
number is treated as `n + 0ε`. To differentiate an expression with respect
to `x`, give `x` the value `a + eps`; `tangent` of the result is the
derivative at `a`.

## Precision and limitations

- All numbers are Haskell `Integer`, so they do not overflow (for
  example, `matFib` on 100 gives the exact 21-digit result). There are no
  fractional numbers.
- Shapes are checked when the program runs. `+`, `-` and `*` on two
  matrices of different shapes, or `@` where the number of columns on the
  left does not match the number of rows on the right, stop with an error.
  Shapes are not checked before the program runs.
- An index out of range causes a Haskell runtime error.
- `@` on an empty matrix causes a Haskell runtime error.
- Dual numbers cannot be put inside matrices or combined with matrices.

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
└── examples/         -- example programs in concrete syntax (for the parser, mostly empty for now)
```
