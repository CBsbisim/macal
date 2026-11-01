module Examples where
import Syntax
import Eval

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
  