module MyTaffyBar.Logging (logToTmpFile) where

import Data.Time (defaultTimeLocale, formatTime, getCurrentTime, getZonedTime)
import System.IO

logToBottom :: String -> IO ()
logToBottom msg = do
  logToTmpFile "bottom" msg

logToTop :: String -> IO ()
logToTop msg = do
  logToTmpFile "top" msg

logToTmpFile :: String -> String -> IO ()
logToTmpFile pos msg = do
  let path = "/tmp/my-taffybar-" ++ pos ++ ".log"
  now <- getZonedTime
  let timestamped = formatTime defaultTimeLocale "%F %T%z" now ++ " - " ++ msg ++ "\n"
  appendFile path timestamped
