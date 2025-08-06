{-# LANGUAGE OverloadedStrings #-}
module MyTaffyBar.Main where

import Data.Default (def)
import qualified Data.Text as T
import GI.Gtk.Objects.Widget (Widget)
import MyTaffyBar.Logging (logToTmpFile)
import System.Environment (getArgs)
import System.Process
import System.Taffybar
import System.Taffybar.SimpleConfig
import System.Taffybar.Widget
import MyTaffyBar.Top
import MyTaffyBar.Bottom

import System.Taffybar.Context (TaffyIO)

main :: IO ()
main = do
  args <- getArgs
  logToTmpFile "main" "Starting my-taffybar..."
  
  let position = case args of
        ["bottom"] -> Bottom
        _ -> Top -- default to top
        
  let widgetConfig = case args of
        ["top"] -> topBarWidgets
        ["bottom"] -> bottomBarWidgets  
        _ -> topBarWidgets -- default to top
  
  let config = def { 
        barPosition = position,
        startWidgets = do
          (startWs, _, _) <- widgetConfig
          return startWs,
        centerWidgets = do
          (_, centerWs, _) <- widgetConfig
          return centerWs,
        endWidgets = do
          (_, _, endWs) <- widgetConfig
          return endWs
      }
  
  startTaffybar $ toTaffybarConfig config