module Main where

import System.Environment (getArgs)
--import Parser (parseProgram)
import Eval (execCom, initFromArgs, result) 
import Syntax (Com)