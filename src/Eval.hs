module Eval where
import Syntax
import Data.List (transpose)
-- Semantics

type State = Loc -> Value

initialState :: State
initialState _ = VNum 0

update :: State -> Loc -> Value -> State
update s l v l' = if l == l' then v else s l'

sameShape :: Value -> Value -> Bool
sameShape (VMat x) (VMat y) = map length x == map length y
sameShape _ _ = error "Expected matrix, got number"

arith :: (Number -> Number -> Number) -> Value -> Value -> Value -- TODO: check sameShape
arith op (VNum x) (VNum y) = VNum (op x y)
arith op (VMat x) (VNum y) = VMat (map (map(\e -> op e y)) x)
arith op (VNum x) (VMat y) = VMat (map (map(\e -> op x e)) y)
arith op (VMat x) (VMat y) = VMat(zipWith (zipWith (op)) x y)
arith _ _ _ = error "Arithmetic calculation for 3D matrix not supported"

matMul :: ([[Number]] -> [[Number]] -> [[Number]]) --A@B
matMul x y = map (\row -> map (\col -> sum (zipWith (*) row col) ) (transpose y)) x

evCal :: State -> Cal -> Value
evCal s (CNum n) = VNum n
evCal s (CLoc l) = s l
evCal s (CPlus a b) = arith (+) (evCal s a) (evCal s b)
evCal s (CSub  a b) = arith (-) (evCal s a) (evCal s b)
evCal s (CMult a b) = arith (*) (evCal s a) (evCal s b)
evCal s (CMat m) = VMat (map (map (\e -> case evCal s e of
                                           VNum n -> n
                                           VMat _ ->  error "Expected number, got 2D matrix"
                                           VList _ -> error "Expected number, got 3D matrix")) m)
evCal s (CList ml) = VList (map (\e -> case evCal s e of
                                           VNum _ -> error "Expected 2D matrix, got number"
                                           VMat x -> x
                                           VList _ -> error "Expected 2D matrix, got 3D matrix") ml)
evCal s (CGet b k) = case (evCal s b, evCal s k) of
  (VList x, VNum k) -> VMat (x !! fromInteger k)
  _ -> error "Get needs a batch and a number"
evCal s (CLen b) = case evCal s b of
  VList x -> VNum(toInteger(length x))
  _       -> error "..."
evCal s (CMatMul a b) = case (evCal s a, evCal s b) of   -- TODO: shape check
  (VMat x, VMat y) -> VMat(matMul x y)
  _ -> error "Expected two 2D matrix, got something else"
evCal s (CIndex m i j) = case (evCal s m, evCal s i, evCal s j) of
  (VMat x, VNum r, VNum c) -> VNum ((x !! fromInteger r) !! fromInteger c)
  _ -> error "Indexing needs a 2D matrix and two numbers"

evBCal :: State -> BCal -> Bool
evBCal s BTrue = True
evBCal s BFalse = False
evBCal s (BEq a b) = evCal s a == evCal s b
evBCal s (BLeq a b) = case (evCal s a, evCal s b) of
  (VNum x, VNum y) -> x <= y
  _ -> error "Expected numbers for comparison"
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

initFromArgs :: [Value] -> State
initFromArgs args = foldl (\ s (i,n) -> update s (Loc i) n) initialState $ zip [0..] args

result :: State -> Value
result s = s (Loc 0) 
