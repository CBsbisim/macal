module Eval where

import Syntax
-- Semantics
type State = Loc -> Number

initialState :: State
initialState _ = 0

update :: State -> Loc -> Number -> State
update s l n l' = if l == l' then n else s l'

evCal :: State -> Cal -> Number
evCal s (CNum n) = n
evCal s (CLoc l) = s l
evCal s (CPlus a b) = evCal s a + evCal s b
evCal s (CSub a b) = evCal s a - evCal s b
evCal s (CMult a b) = evCal s a * evCal s b
evCal s (CMat m) = undefined  -- Placeholder for matrix evaluation
evCal s (CMatMul a b) = undefined  -- Placeholder for matrix multiplication
evCal s (CIndex m i j) = undefined  -- Placeholder for matrix indexing

evBCal :: State -> BCal -> Bool
evBCal s BTrue = True
evBCal s BFalse = False
evBCal s (BEq a b) = evCal s a == evCal s b
evBCal s (BLeq a b) = evCal s a <= evCal s b
evBCal s (BNot b) = not (evBCal s b)
evBCal s (BAnd b1 b2) = evBCal s b1 && evBCal s b2
evBCal s (BOr b1 b2) = evBCal s b1 || evBCal s b2

exCom :: Com -> State -> State
exCom CSkip s = s
exCom (CAssign l a) s = update s l (evCal s a)
exCom (CSeq c1 c2) s = exCom c2 (exCom c1 s)
exCom (CIf b c1 c2) s = if evBCal s b then exCom c1 s else exCom c2 s
exCom (CWhile b c) s = if evBCal s b then exCom (CWhile b c) (exCom c s) else s

-- Helpers/conventions

initFromArgs :: [Number] -> State
initFromArgs args = foldl (\ s (i,n) -> update s (Loc i) n) initialState $ zip [0..] args

showLoc :: State -> Loc -> String
showLoc s l = show l ++ ": " ++ show (s l)

showStateUpTo :: Integer -> State -> String
showStateUpTo n s = concatMap (\ i -> showLoc s (Loc i) ++ ", ") [0..n] ++ "[...]"

result :: State -> Number
result s = s (Loc 0) 
