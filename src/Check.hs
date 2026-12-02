module Check where
import Syntax

-- The static checker tracks shapes only; dual numbers are treated as numbers, and misuse of dual numbers with matrices is caught at runtime.
-- Conditions in if and while are not checked statically; comparing a matrix with ≤ is caught at runtime.

type TyEnv = Loc -> Ty

-- Type Checking Tool for arithmetic operations.
elemTy :: Ty -> Ty -> Ty
elemTy ta tb = case (ta, tb) of
    (TNum, TNum) -> TNum
    (TMat m n, TNum) -> TMat m n
    (TNum, TMat m n) -> TMat m n
    (TMat m n, TMat p q) -> 
        if m == p && n == q
        then TMat m n
        else error "Shape mismatch in element-wise arithmetic operation"

-- Type Checking   

-- type checking for expressions
checkCal :: TyEnv -> Cal -> Ty
checkCal env (CNum _) = TNum
checkCal env (CMat m) 
    | null m = error "Matrix cannot be empty"
    | any (\row -> length row /= length (head m)) m = error "Row lengths should be the same in matrix"
    | not (all isNum (concat m)) = error "Matrix entries should be numbers"
    | otherwise = TMat (toInteger(length m)) (toInteger(length (head m)))
    where isNum e = checkCal env e == TNum
checkCal env (CLoc l) = env l

-- element-wise matrix operations
checkCal env (CPlus a b) = elemTy (checkCal env a) (checkCal env b)
checkCal env (CSub  a b) = elemTy (checkCal env a) (checkCal env b)
checkCal env (CMult a b) = elemTy (checkCal env a) (checkCal env b)
checkCal env (CMatMul a b) = case (checkCal env a, checkCal env b) of
    (TMat m n, TMat p q) -> if n == p then TMat m q else error "Shape mismatch in matrix multiplication"
    _ -> error "Matrix multiplication requires two matrices"
checkCal env (CIndex m i j) = case (checkCal env m, checkCal env i, checkCal env j) of 
    (TMat r c, TNum, TNum) -> TNum
    _ -> error "Indexing requires a matrix and two numbers"
-- dual numbers are treated as numbers by the shape checker
checkCal env CEps = TNum
checkCal env (CTangent e) = case checkCal env e of
    TNum -> TNum
    _ -> error "tangent expects a number or dual number"
checkCal env (CPrimal e) = case checkCal env e of
    TNum -> TNum
    _ -> error "primal expects a number or dual number"

-- locations assigned anywhere in a command
assigned :: Com -> [Loc]
assigned CSkip = []
assigned (CAssign l _) = [l]
assigned (CSeq c1 c2) = assigned c1 ++ assigned c2
assigned (CIf _ c1 c2) = assigned c1 ++ assigned c2
assigned (CWhile _ c) = assigned c

-- type checking for commands (strict: errors are raised as soon as the result is forced)
checkCom :: TyEnv -> Com -> TyEnv
checkCom env CSkip = env
checkCom env (CAssign l e) =
    let t = checkCal env e
    in t `seq` (\loc -> if loc == l then t else env loc)
checkCom env (CSeq c1 c2) =
    let env1 = checkCom env c1
    in env1 `seq` checkCom env1 c2
checkCom env (CIf _ c1 c2) =
    let env1 = checkCom env c1
        env2 = checkCom env c2
        ls = assigned c1 ++ assigned c2
    in env1 `seq` env2 `seq`
       if all (\l -> env1 l == env2 l) ls
         then env1
         else error "Type mismatch in branches of if statement"
checkCom env (CWhile _ c) =
    let env' = checkCom env c
    in env' `seq`
       if all (\l -> env' l == env l) (assigned c)
         then env
         else error "Type mismatch in while loop body"

-- initial enviroment for type checking
typeOf :: Value -> Ty
typeOf (VNum _) = TNum
typeOf (VMat m) = TMat (toInteger(length m)) (toInteger(length (head m)))
typeOf (VDual _ _) = TNum

-- AI wrote this function, need to figure out later!!!!
inputEnv :: [Value] -> TyEnv
inputEnv args = foldl (\ env (i,n) -> \loc -> if loc == Loc i then typeOf n else env loc) initialEnv $ zip [0..] args

initialEnv :: TyEnv
initialEnv _ = TNum