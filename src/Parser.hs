module Parser where

import Data.Char (isAlpha, isAlphaNum, isDigit, isSpace)
import Syntax

data Token
  = TokNum Integer
  | TokIdent String
  | TokAssign      -- :=
  | TokSemi        -- ;
  | TokComma       -- ,
  | TokLBracket    -- [
  | TokRBracket    -- ]
  | TokBraceL      -- {
  | TokBraceR      -- }
  | TokParenL      -- (
  | TokParenR      -- )
  | TokPlus        -- +
  | TokMinus       -- -
  | TokStar        -- *
  | TokAt          -- @
  | TokEq          -- =
  | TokLeq         -- <=
  | TokLt          -- <
  | TokAnd         -- &&
  | TokOr          -- ||
  deriving (Eq, Show)

tokenize :: String -> Either String [Token]
tokenize [] = Right []
tokenize (c:cs)
  | isSpace c = tokenize cs
  | isDigit c =
      let (ds, rest) = span isDigit (c:cs)
      in (TokNum (read ds) :) <$> tokenize rest
  | isAlpha c || c == '_' =
      let (idStr, rest) = span (\x -> isAlphaNum x || x == '_') (c:cs)
      in (TokIdent idStr :) <$> tokenize rest
tokenize (':' : '=' : rest) = (TokAssign :) <$> tokenize rest
tokenize ('<' : '=' : rest) = (TokLeq    :) <$> tokenize rest
tokenize ('<' : rest)       = (TokLt     :) <$> tokenize rest
tokenize ('&' : '&' : rest) = (TokAnd    :) <$> tokenize rest
tokenize ('|' : '|' : rest) = (TokOr     :) <$> tokenize rest
tokenize (';' : rest)       = (TokSemi     :) <$> tokenize rest
tokenize (',' : rest)       = (TokComma    :) <$> tokenize rest
tokenize ('[' : rest)       = (TokLBracket :) <$> tokenize rest
tokenize (']' : rest)       = (TokRBracket :) <$> tokenize rest
tokenize ('{' : rest)       = (TokBraceL   :) <$> tokenize rest
tokenize ('}' : rest)       = (TokBraceR   :) <$> tokenize rest
tokenize ('(' : rest)       = (TokParenL   :) <$> tokenize rest
tokenize (')' : rest)       = (TokParenR   :) <$> tokenize rest
tokenize ('+' : rest)       = (TokPlus     :) <$> tokenize rest
tokenize ('-' : rest)       = (TokMinus    :) <$> tokenize rest
tokenize ('*' : rest)       = (TokStar     :) <$> tokenize rest
tokenize ('@' : rest)       = (TokAt       :) <$> tokenize rest
tokenize ('=' : rest)       = (TokEq       :) <$> tokenize rest
tokenize (c : _)            = Left $ "Unexpected character in input: " ++ [c]

type VarMap = [(String, Loc)]
type P a = VarMap -> [Token] -> Either String (a, VarMap, [Token])

parseProgram :: String -> Either String Com
parseProgram src = do
  toks <- tokenize src
  let initVm = collectFixedVars toks
  (com, _vars, rest) <- parseCom initVm toks
  if null rest
    then Right com
    else Left $ "Unexpected trailing tokens: " ++ show rest

-- | Pre-register x0, x1, ... found anywhere in the token stream so dynamic
-- variables never claim their Loc slots.
collectFixedVars :: [Token] -> VarMap
collectFixedVars = go []
  where
    go acc [] = acc
    go acc (TokIdent name : rest) =
      case parseFixedLoc name of
        Just loc | name `notElem` map fst acc -> go (acc ++ [(name, loc)]) rest
        _ -> go acc rest
    go acc (_ : rest) = go acc rest

-- | Resolve x0, x1, ... to Loc 0, Loc 1, ...; assign other variables
-- to the next unused Loc index.
resolveVar :: String -> VarMap -> (Loc, VarMap)
resolveVar name vm =
  case parseFixedLoc name of
    Just fixed -> (fixed, vm)
    Nothing ->
      case lookup name vm of
        Just loc -> (loc, vm)
        Nothing ->
          let used = [n | (_, Loc n) <- vm]
              nextIdx = head [k | k <- [0..], k `notElem` used]
              newLoc = Loc nextIdx
          in (newLoc, vm ++ [(name, newLoc)])

parseFixedLoc :: String -> Maybe Loc
parseFixedLoc ('x' : ds)
  | not (null ds) && all isDigit ds = Just (Loc (read ds))
parseFixedLoc _ = Nothing

-- ---- Commands ----

parseCom :: P Com
parseCom vm ts = do
  (c1, vm1, ts1) <- parseSingleCom vm ts
  case ts1 of
    (TokSemi : ts2) ->
      if null ts2
        then Right (c1, vm1, [])
        else do
          (c2, vm2, ts3) <- parseCom vm1 ts2
          Right (CSeq c1 c2, vm2, ts3)
    _ -> Right (c1, vm1, ts1)

parseSingleCom :: P Com
parseSingleCom _ [] = Left "Unexpected end of input while parsing command"
parseSingleCom vm (TokBraceL : ts) = do
  (c, vm1, ts1) <- parseCom vm ts
  ts2 <- expectToken TokBraceR ts1
  Right (c, vm1, ts2)
parseSingleCom vm (TokIdent "skip" : ts) = Right (CSkip, vm, ts)
parseSingleCom vm (TokIdent "if" : ts) = do
  (b, vm1, ts1) <- parseBCal vm ts
  ts2 <- expectIdent "then" ts1
  (c1, vm2, ts3) <- parseSingleCom vm1 ts2
  ts4 <- expectIdent "else" ts3
  (c2, vm3, ts5) <- parseSingleCom vm2 ts4
  Right (CIf b c1 c2, vm3, ts5)
parseSingleCom vm (TokIdent "while" : ts) = do
  (b, vm1, ts1) <- parseBCal vm ts
  ts2 <- expectIdent "do" ts1
  (c, vm2, ts3) <- parseSingleCom vm1 ts2
  Right (CWhile b c, vm2, ts3)
parseSingleCom vm (TokIdent name : TokAssign : ts) = do
  let (loc, vm1) = resolveVar name vm
  (e, vm2, ts1) <- parseCal vm1 ts
  Right (CAssign loc e, vm2, ts1)
parseSingleCom _ ts = Left $ "Expected command, got: " ++ show (take 5 ts)

expectIdent :: String -> [Token] -> Either String [Token]
expectIdent kw (TokIdent s : ts) | s == kw = Right ts
expectIdent kw ts = Left $ "Expected keyword '" ++ kw ++ "', got: " ++ show (take 3 ts)

-- ---- Boolean Expressions ----

parseBCal :: P BCal
parseBCal = parseBOr

parseBOr :: P BCal
parseBOr vm ts = do
  (b1, vm1, ts1) <- parseBAnd vm ts
  go b1 vm1 ts1
  where
    go acc curVm (TokOr : rest) = do
      (b2, vm2, rest') <- parseBAnd curVm rest
      go (BOr acc b2) vm2 rest'
    go acc curVm rest = Right (acc, curVm, rest)

parseBAnd :: P BCal
parseBAnd vm ts = do
  (b1, vm1, ts1) <- parseBNot vm ts
  go b1 vm1 ts1
  where
    go acc curVm (TokAnd : rest) = do
      (b2, vm2, rest') <- parseBNot curVm rest
      go (BAnd acc b2) vm2 rest'
    go acc curVm rest = Right (acc, curVm, rest)

parseBNot :: P BCal
parseBNot vm (TokIdent "not" : ts) = do
  (b, vm1, ts1) <- parseBNot vm ts
  Right (BNot b, vm1, ts1)
parseBNot vm ts = parseBAtom vm ts

parseBAtom :: P BCal
parseBAtom vm (TokIdent "true" : ts)  = Right (BTrue, vm, ts)
parseBAtom vm (TokIdent "false" : ts) = Right (BFalse, vm, ts)
parseBAtom vm (TokParenL : ts) = do
  (b, vm1, ts1) <- parseBCal vm ts
  ts2 <- expectToken TokParenR ts1
  Right (b, vm1, ts2)
parseBAtom vm ts = do
  (e1, vm1, ts1) <- parseCal vm ts
  case ts1 of
    (TokEq : ts2) -> do
      (e2, vm2, ts3) <- parseCal vm1 ts2
      Right (BEq e1 e2, vm2, ts3)
    (TokLeq : ts2) -> do
      (e2, vm2, ts3) <- parseCal vm1 ts2
      Right (BLeq e1 e2, vm2, ts3)
    (TokLt : ts2) -> do
      -- Translate e1 < e2 as not (e2 <= e1).
      (e2, vm2, ts3) <- parseCal vm1 ts2
      Right (BNot (BLeq e2 e1), vm2, ts3)
    _ -> Left $ "Expected '=', '<=' or '<' in boolean expression, got: " ++ show (take 3 ts1)

-- ---- Expressions ----

parseCal :: P Cal
parseCal = parseAddSub

parseAddSub :: P Cal
parseAddSub vm ts = do
  (e1, vm1, ts1) <- parseMul vm ts
  go e1 vm1 ts1
  where
    go acc curVm (TokPlus : rest) = do
      (e2, vm2, rest') <- parseMul curVm rest
      go (CPlus acc e2) vm2 rest'
    go acc curVm (TokMinus : rest) = do
      (e2, vm2, rest') <- parseMul curVm rest
      go (CSub acc e2) vm2 rest'
    go acc curVm rest = Right (acc, curVm, rest)

parseMul :: P Cal
parseMul vm ts = do
  (e1, vm1, ts1) <- parsePostfix vm ts
  go e1 vm1 ts1
  where
    go acc curVm (TokStar : rest) = do
      (e2, vm2, rest') <- parsePostfix curVm rest
      go (CMult acc e2) vm2 rest'
    go acc curVm (TokAt : rest) = do
      (e2, vm2, rest') <- parsePostfix curVm rest
      go (CMatMul acc e2) vm2 rest'
    go acc curVm rest = Right (acc, curVm, rest)

parsePostfix :: P Cal
parsePostfix vm ts = do
  (e, vm1, ts1) <- parseAtom vm ts
  go e vm1 ts1
  where
    go acc curVm (TokLBracket : rest) = do
      (i, vm2, rest1) <- parseCal curVm rest
      rest2 <- expectToken TokComma rest1
      (j, vm3, rest3) <- parseCal vm2 rest2
      rest4 <- expectToken TokRBracket rest3
      go (CIndex acc i j) vm3 rest4
    go acc curVm rest = Right (acc, curVm, rest)

parseAtom :: P Cal
parseAtom vm (TokNum n : ts) = Right (CNum n, vm, ts)
parseAtom vm (TokIdent "eps" : ts) = Right (CEps, vm, ts)
parseAtom vm (TokIdent "primal" : TokParenL : ts) = do
  (e, vm1, ts1) <- parseCal vm ts
  ts2 <- expectToken TokParenR ts1
  Right (CPrimal e, vm1, ts2)
parseAtom vm (TokIdent "tangent" : TokParenL : ts) = do
  (e, vm1, ts1) <- parseCal vm ts
  ts2 <- expectToken TokParenR ts1
  Right (CTangent e, vm1, ts2)
parseAtom vm (TokIdent name : ts) =
  let (loc, vm1) = resolveVar name vm
  in Right (CLoc loc, vm1, ts)
parseAtom vm (TokParenL : ts) = do
  (e, vm1, ts1) <- parseCal vm ts
  ts2 <- expectToken TokParenR ts1
  Right (e, vm1, ts2)
parseAtom vm (TokLBracket : ts) = parseMatrix vm ts
parseAtom _ ts = Left $ "Expected expression, got: " ++ show (take 4 ts)

parseMatrix :: P Cal
parseMatrix vm ts = do
  (rows, vm1, ts1) <- parseRows vm ts
  ts2 <- expectToken TokRBracket ts1
  Right (CMat rows, vm1, ts2)

parseRows :: P [[Cal]]
parseRows vm (TokLBracket : ts) = do
  (r1, vm1, ts1) <- parseExprList vm ts
  ts2 <- expectToken TokRBracket ts1
  go [r1] vm1 ts2
  where
    go acc curVm (TokComma : TokLBracket : rest) = do
      (r, vm2, rest1) <- parseExprList curVm rest
      rest2 <- expectToken TokRBracket rest1
      go (acc ++ [r]) vm2 rest2
    go acc curVm rest = Right (acc, curVm, rest)
parseRows vm ts = do
  (r1, vm1, ts1) <- parseExprList vm ts
  Right ([r1], vm1, ts1)

parseExprList :: P [Cal]
parseExprList vm ts = do
  (e1, vm1, ts1) <- parseCal vm ts
  go [e1] vm1 ts1
  where
    go acc curVm (TokComma : rest) = do
      (e, vm2, rest') <- parseCal curVm rest
      go (acc ++ [e]) vm2 rest'
    go acc curVm rest = Right (acc, curVm, rest)

expectToken :: Token -> [Token] -> Either String [Token]
expectToken expected (t : ts) | t == expected = Right ts
expectToken expected ts = Left $ "Expected token " ++ show expected ++ ", got: " ++ show (take 3 ts)