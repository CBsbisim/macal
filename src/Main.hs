module Main where

import System.Environment (getArgs)
--import Parser (parseProgram)
import Eval (exec, input, result) 
import Syntax (Com)
import Check (checkCom, TyEnv, TNum, TMat)