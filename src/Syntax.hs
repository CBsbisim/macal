module Syntax where
-- Syntax

newtype Loc = Loc Integer
  deriving (Eq, Show)

type Number = Integer

data Cal =
    CNum Number
  | CLoc Loc
  | CPlus Cal Cal
  | CSub Cal Cal
  | CMult Cal Cal
  -- matrix literal
  | CMat [[Cal]]
  | CList [Cal]            -- batch/3D matrix/matrix list
  | CGet Cal Cal           -- batch[k]
  | CLen Cal
  | CMatMul Cal Cal        -- A @ B
  | CIndex Cal Cal Cal    -- M[i,j]
  --Dual number operations
  | CEps
  | CTangent Cal
  | CPrimal Cal
  deriving (Eq, Show)

--Different shapes of values supported
data Value = VNum Number | VDual Integer Integer | VMat [[Number]] | VList [[[Number]]] -- VList: a batch of matrices, all of the same shape
    deriving (Eq, Show)                     

data Ty = TNum | TMat Integer Integer | TList Integer Integer Integer   --to store the shape of data
    deriving (Eq, Show)
                  
data BCal =
    BTrue
  | BFalse
  | BEq Cal Cal
  | BLeq Cal Cal
  | BNot BCal
  | BAnd BCal BCal
  | BOr BCal BCal
  deriving (Eq, Show)

data Com =
    CSkip
  | CAssign Loc Cal
  | CSeq Com Com
  | CIf BCal Com Com
  | CWhile BCal Com
  deriving (Eq, Show)

infixr 1 `CSeq`