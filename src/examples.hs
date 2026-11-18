module Examples where
import Syntax
import Eval

------------------------------------------------------------------------
-- Brief Examples of Programs in Macal

add :: Com
add = CAssign (Loc 0) (CPlus (CLoc (Loc 0))(CLoc (Loc 1)))
-- result (exec add (input [VNum 1, VNum 2]))

half :: Com
half = 
    CAssign (Loc 1) (CLoc (Loc 0)) `CSeq`
    CAssign (Loc 2) (CNum 0)`CSeq`
    CWhile(BLeq (CNum 0) (CSub (CLoc (Loc 1)) (CNum 2)))
    (
        CAssign (Loc 1) (CSub (CLoc (Loc 1)) (CNum 2))`CSeq`
        CAssign (Loc 2) (CPlus (CLoc (Loc 2))(CNum 1))
    )
    `CSeq`
    CAssign (Loc 0) (CLoc (Loc 2))
-- result (exec half (input [VNum 7]))
-- take 15 (map (\n -> result (exec half (input [VNum n]))) [0..])

fact :: Com
fact = 
    CIf (BEq (CLoc (Loc 0)) (CNum 0)) (CAssign (Loc 0)(CNum 1))
    (
        CAssign (Loc 1) (CLoc (Loc 0)) `CSeq`
        CAssign (Loc 2) (CLoc (Loc 0))`CSeq`
        CWhile(BLeq (CNum 2) (CLoc (Loc 1)))
        (
            CAssign (Loc 1)(CSub (CLoc (Loc 1)) (CNum 1))`CSeq`
            CAssign (Loc 2) (CMult (CLoc (Loc 2)) (CLoc (Loc 1)))
        )`CSeq`
        CAssign (Loc 0)(CLoc (Loc 2))
    )
-- result(exec fact(input[VNum 0]))
-- result(exec fact(input[VNum 5]))
-- take 15 (map (\n -> result (exec fact (input [VNum n]))) [0..])

fib :: Com
fib = 
    CAssign (Loc 1) (CNum 0) `CSeq`
    CAssign (Loc 2) (CNum 1) `CSeq`
    CAssign (Loc 3) (CNum 0) `CSeq`
    CWhile(BNot (BLeq (CLoc (Loc 0)) (CLoc (Loc 3))))
    (
        CAssign (Loc 4) (CPlus (CLoc (Loc 1)) (CLoc (Loc 2)))`CSeq`
        CAssign (Loc 1) (CLoc (Loc 2)) `CSeq`
        CAssign (Loc 2) (CLoc (Loc 4)) `CSeq`
        CAssign (Loc 3) (CPlus (CLoc (Loc 3)) (CNum 1))
    )`CSeq`
    CAssign (Loc 0) (CLoc (Loc 1))
-- result(exec fib(input[VNum 0]))
-- result(exec fib(input[VNum 5]))

------------------------------------------------------------------------
-- Matrix Examples in Macal

-- compute the nth Fibonacci number using matrix exponentiation

matFib :: Com
matFib =
  CAssign (Loc 1) (CMat [[CNum 1,CNum 0],[CNum 0,CNum 1]]) `CSeq`
  CAssign (Loc 2) (CMat [[CNum 1,CNum 1],[CNum 1,CNum 0]]) `CSeq`
  CAssign (Loc 3) (CNum 0) `CSeq`
  CWhile(BNot (BLeq (CLoc (Loc 0)) (CLoc (Loc 3))))
  (
    CAssign (Loc 1) (CMatMul (CLoc (Loc 1)) (CLoc (Loc 2))) `CSeq`
    CAssign (Loc 3) (CPlus (CLoc (Loc 3))(CNum 1))
  ) `CSeq`
  CAssign (Loc 0) (CIndex(CLoc (Loc 1))(CNum 0) (CNum 1))
-- take 15 (map (\n -> result (exec matFib (input [VNum n]))) [0..])
-- take 15 (map (\n -> exec matFib (input [VNum n])(Loc 1)) [0..])

-- price prediction using multilinear regression

---- price = 3 * area + 10 * floors + 15 * bedrooms - 2 * age + 50(noise)
---- price: £k, area: m2, floors: int, bedrooms: int, age: int, noise: int 
---- Input:  Loc 0 = X, an n x 4 matrix (area m2, floors, bedrooms, age), one house per row
---- Output: Loc 0 = P, an n x 1 matrix of predicted prices (£k)
housePricePred :: Com
housePricePred =
  -- w: 4 x 1 weights
  CAssign (Loc 1) (CMat [[CNum 3], [CNum 10], [CNum 15], [CNum (-2)]]) `CSeq`
  -- b: bias
  CAssign (Loc 2) (CNum 50) `CSeq`
  -- P = X @ w + b
  CAssign (Loc 0) (CPlus (CMatMul (CLoc (Loc 0)) (CLoc (Loc 1))) (CLoc (Loc 2)))
-- result (exec housePricePred (input [VMat [[80,2,3,10],[120,3,4,5],[60,1,2,30]]]))      -- expected: VMat [[335],[490],[210]]
-- result (exec housePricePred (input [VMat [[80,2,3]]]))      -- expected: error "Shape mismatch in @" (only 3 features)

------------------------------------------------------------------------
-- Dual Numbers Examples in Macal

-- get the derivative of f(x) = x^n at x = a

---- Input: a, n
---- Output: f'(a) = n * a^(n-1)
derivativeofxn :: Com
derivativeofxn =
  CAssign (Loc 2) (CPlus (CLoc (Loc 0)) (CEps)) `CSeq`
  CAssign (Loc 3) (CNum 1) `CSeq`
  CAssign (Loc 4) (CNum 0) `CSeq`
  CWhile(BNot (BLeq (CLoc (Loc 1)) (CLoc (Loc 4))))
  (
    CAssign (Loc 3) (CMult (CLoc (Loc 3)) (CLoc (Loc 2))) `CSeq`
    CAssign (Loc 4) (CPlus (CLoc (Loc 4)) (CNum 1))
  ) `CSeq`
  CAssign (Loc 0) (CTangent (CLoc (Loc 3)))
-- result (exec derivativeofxn (input [VNum 2, VNum 3]))
-- take 6 (map (\a -> result (exec derivativeofxn (input [VNum a, VNum 3]))) [0..])

-- get the derivative of polynomial function, for instance, f(x) = x^3 + 2 * x^2 + 3 * x + 4 at a = a

---- f(x) could be separated into f(x) = x^3 + 2 * x^2 + 3 * x + 4 = (x^3) + (2 * x^2) + (3 * x) + (4)
---- VMat [[1,3],[2,2],[3,1],[4,0]] is the representation of f(x) in Macal

-- Tool: computes c * (a + eps)^e using c in Loc 5 and e in Loc 6,
---- and adds the result to total in Loc 3.
getDual :: Com
getDual =
  CAssign (Loc 7) (CNum 1) `CSeq`                                   -- term = 1
  CAssign (Loc 8) (CNum 0) `CSeq`                                   -- k = 0
  CWhile (BNot (BLeq (CLoc (Loc 6)) (CLoc (Loc 8))))                 -- while (k < e)
  (
    CAssign (Loc 7) (CMult (CLoc (Loc 7)) (CLoc (Loc 2))) `CSeq`    -- term = term * (a + eps)
    CAssign (Loc 8) (CPlus (CLoc (Loc 8)) (CNum 1))                 -- k = k + 1
  ) `CSeq`
  CAssign (Loc 3) (CPlus (CLoc (Loc 3)) (CMult (CLoc (Loc 5)) (CLoc (Loc 7))))

-- Main program: computes the total derivative of a polynomial f(x)
derivativePoly :: Integer -> Com
derivativePoly n =
  CAssign (Loc 2) (CPlus (CLoc (Loc 1)) CEps) `CSeq`
  CAssign (Loc 3) (CNum 0) `CSeq`
  CAssign (Loc 4) (CNum 0) `CSeq`
  CWhile (BNot (BLeq (CNum n) (CLoc (Loc 4))))
  (
    CAssign (Loc 5) (CIndex (CLoc (Loc 0)) (CLoc (Loc 4)) (CNum 0)) `CSeq`
    CAssign (Loc 6) (CIndex (CLoc (Loc 0)) (CLoc (Loc 4)) (CNum 1)) `CSeq`
    getDual `CSeq`
    CAssign (Loc 4) (CPlus (CLoc (Loc 4)) (CNum 1))
  ) `CSeq`
  CAssign (Loc 0) (CTangent (CLoc (Loc 3)))
-- result (exec (derivativePoly 4) (input [VMat [[1, 3], [2, 2], [3, 1], [4, 0]], VNum 2]))
-- map (\a -> result (exec (derivativePoly 4) (input [VMat [[1, 3], [2, 2], [3, 1], [4, 0]], VNum a]))) [0..5]

-- get the derivative of f(x) = x^n at x = a, using getDual and derivativePoly

---- Input: VMat [[1, n]], VNum a
---- Output: f'(a) = n * a^(n-1)
derivative :: Com
derivative = derivativePoly 1
-- result (exec derivative (input [VMat [[1, 3]], VNum 2]])
-- take 6 (map (\a -> result (exec derivative (input [VMat [[1, 3]], VNum a]))) [0..])






