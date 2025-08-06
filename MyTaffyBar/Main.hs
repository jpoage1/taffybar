module MyTaffyBar.Main where

import Data.Default (def)
import MyTaffyBar.Logging (logToTmpFile)
import System.Environment (getArgs)
import System.Taffybar
import System.Taffybar.SimpleConfig
import System.Taffybar.Context (TaffyIO)

import MyTaffyBar.Top
import MyTaffyBar.Bottom

main = do
  args <- getArgs
  let (position, startWs, centerWs, endWs) = case args of
        ["top"] -> let (s, c, e) = topBarWidgets in (Top, s, c, e)
        ["bottom"] -> let (s, c, e) = bottomBarWidgets in (Bottom, s, c, e)
        _ -> let (s, c, e) = topBarWidgets in (Top, s, c, e) -- default to top
  logToTmpFile (show position) "Starting my-taffybar..."
  let config = def {barPosition = position, startWidgets = startWs, centerWidgets = centerWs, endWidgets = endWs}
  do 
    startTaffybar $ toTaffybarConfig config
    