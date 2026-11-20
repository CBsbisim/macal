module Main where

import Check (checkCom)
import Eval (evCal, exec, input, inputEnv, result)
import Parser (parseMatrix, parseProgram, tokenize)
import Syntax (Value (..))
import System.Environment (getArgs)
import System.Exit (exitFailure)
import Text.Read (readMaybe)

-- | Parse a single CLI argument as either an integer (VNum) or a matrix literal.
parseCliVal :: String -> Either String Value
parseCliVal s =
  case readMaybe s :: Maybe Integer of
    Just n -> Right (VNum n)
    Nothing -> do
      toks <- tokenize s
      (matExpr, _, rest) <- parseMatrix [] toks
      if null rest
        then Right (evCal (\_ -> VNum 0) matExpr)
        else Left $ "Unexpected trailing tokens in argument: " ++ show rest

main :: IO ()
main = do
  args <- getArgs
  case args of
    [] -> do
      putStrLn "Usage: macal <program.mx> [arg0 arg1 ...]"
      exitFailure
    (filePath : restArgs) -> do
      src <- readFile filePath
      case parseProgram src of
        Left err -> do
          putStrLn $ "Parse error: " ++ err
          exitFailure
        Right prog -> case mapM parseCliVal restArgs of
          Left err -> do
            putStrLn $ "Argument error: " ++ err
            exitFailure
          Right cliVals -> do
            let env0 = inputEnv cliVals
                _env1 = checkCom env0 prog
                st0 = input cliVals
                st1 = exec prog st0
            print (result st1)