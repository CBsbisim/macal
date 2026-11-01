module Examples where
import Syntax
import Eval

------------------------------------------------------------------------
-- Brief examples of programs in Macal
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
-- Matrix Example of Macal: 

-- Compute the nth Fibonacci number using matrix exponentiation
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

-- Price prediction using linear regression
-- price = 3 * area + 10 * floors + 15 * bedrooms - 2 * age + noise
-- price: £k area: m2, floors: int, bedrooms: int, age: int, noise: int
housePrice :: Com
housePrice =
  -- X: 5 houses x 4 features (area, floors, bedrooms, age)
  CAssign (Loc 1) (CMat [ [CNum 80,  CNum 2, CNum 3, CNum 10]
                        , [CNum 120, CNum 3, CNum 4, CNum 5]
                        , [CNum 60,  CNum 1, CNum 2, CNum 30]
                        , [CNum 150, CNum 2, CNum 5, CNum 2]
                        , [CNum 95,  CNum 2, CNum 3, CNum 20] ]) `CSeq`
  -- w: 4 x 1 weights
  CAssign (Loc 2) (CMat [[CNum 3], [CNum 10], [CNum 15], [CNum (-2)]]) `CSeq`
  -- b: bias
  CAssign (Loc 3) (CNum 50) `CSeq`
  -- P = X @ w + b: 5 x 1 predicted prices
  CAssign (Loc 4) (CPlus (CMatMul (CLoc (Loc 1)) (CLoc (Loc 2))) (CLoc (Loc 3))) `CSeq`
  -- output the price of house i
  CAssign (Loc 0) (CIndex (CLoc (Loc 4)) (CLoc (Loc 0)) (CNum 0))
-- result (exec housePrice (input [VNum 0]))
-- take 5 (map (\i -> result (exec housePrice (input [VNum i]))) [0..])
-- expected: 335, 490, 210, 591, 360
