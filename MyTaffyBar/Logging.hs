module MyTaffyBar.Logging (logToTmpFile, logBottomBar, logTopBar) where

import Data.Time (defaultTimeLocale, formatTime, getCurrentTime, getZonedTime)
import System.IO

logBottomBar :: String -> IO ()
logBottomBar msg = do
  logToTmpFile "bottom" msg

logTopBar :: String -> IO ()
logTopBar msg = do
  logToTmpFile "top" msg

logToTmpFile :: String -> String -> IO ()
logToTmpFile pos msg = do
  let path = "/tmp/my-taffybar-" ++ pos ++ ".log"
  now <- getZonedTime
  let timestamped = formatTime defaultTimeLocale "%F %T%z" now ++ " - " ++ msg ++ "\n"
  appendFile path timestamped
