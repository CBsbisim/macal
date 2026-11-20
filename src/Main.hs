module Main where

import Check (checkCom, inputEnv)
import Eval (exec, input, result)
import Parser (parseProgram)
import Syntax (Com, Value (..))
import System.Environment (getArgs)
import Text.Read (readMaybe)

-- | Run a .mx source file with optional integer arguments mapped to Loc 0, Loc 1, ...
-- via `input` and `inputEnv`.
main :: IO ()
main = do
  args <- getArgs
  case args of
    (filePath : restArgs) -> do
      src <- readFile filePath
      case parseProgram src of
        Left err -> putStrLn $ "Parse error: " ++ err
        Right prog -> do
          let numInputs = [VNum k | Just k <- map readMaybe restArgs]
              env0 = inputEnv numInputs
              _env1 = checkCom env0 prog
              st0 = input numInputs
              st1 = exec prog st0
          print (result st1)
    _ -> putStrLn "Usage: macal <file.mx> [integer args...]"