module MyTaffyBar.Main where

import Data.Default (def)
import MyTaffyBar.Logging (logToTmpFile)
import System.Environment (getArgs)
import System.Taffybar
import System.Taffybar.SimpleConfig
import System.Taffybar.Context (TaffyIO)
import Data.Char (toLower)


import MyTaffyBar.Top
import MyTaffyBar.Bottom

main = do
  args <- getArgs
  let (position, startWs, centerWs, endWs) = case args of
        ["top"] -> let (s, c, e) = topBarWidgets in (Top, s, c, e)
        ["bottom"] -> let (s, c, e) = bottomBarWidgets in (Bottom, s, c, e)
        _ -> let (s, c, e) = topBarWidgets in (Top, s, c, e) -- default to top
  logToTmpFile (map toLower $ show position) "Configuring taffybar..."
  let config = def {barPosition = position, startWidgets = startWs, centerWidgets = centerWs, endWidgets = endWs}
  do
    logToTmpFile (map toLower $ show position) "Starting taffybar..."
    startTaffybar $ toTaffybarConfig config
