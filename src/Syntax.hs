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
  | CMat [[Cal]]            -- matrix literal
  | CMatMul Cal Cal        -- A @ B
  | CIndex Cal Cal Cal    -- M[i,j]
  deriving (Eq, Show)

data Value = VNum Number | VMat [[Number]] 
    deriving (Eq, Show)                     --to allow for function outputting multiple values in the future, especially for matrix operations
                  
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