
{-# LANGUAGE OverloadedStrings #-}
module MyTaffyBar.Main where


import Control.Monad.IO.Class (MonadIO, liftIO)
import Data.Default (def)
import qualified Data.Text as T
import GI.Gtk.Objects.Widget (Widget)
import MyTaffyBar.Logging (logToTmpFile)
import System.Environment (getArgs)
import System.Process
import System.Taffybar
import System.Taffybar.Information.CPU
import System.Taffybar.SimpleConfig
import System.Taffybar.Widget
import System.Taffybar.Widget.Battery
import System.Taffybar.Widget.CommandRunner
import System.Taffybar.Widget.DiskIOMonitor
import System.Taffybar.Widget.FSMonitor
import System.Taffybar.Widget.Generic.Graph
import System.Taffybar.Widget.Generic.PollingGraph
import System.Taffybar.Widget.Generic.PollingLabel
import System.Taffybar.Widget.Layout
import System.Taffybar.Widget.NetworkGraph
import System.Taffybar.Widget.WttrIn
import MyTaffyBar.Mouse (mouseBatteryLevel)
import System.Taffybar.Context (TaffyIO)

import MyTaffyBar.Top

cpuCallback = do
  (_, systemLoad, totalLoad) <- cpuLoad
  return [totalLoad, systemLoad]

-- Define what widgets go on bottom bar
bottomBarWidgets =
  let wttrWidget = textWttrNew "http://wttr.in/Panama_City_Florida?format=4" 60
      notifications = notifyAreaNew defaultNotificationConfig
      fsMonitorWidget =
        fsMonitorNew
          10
          [ "/",
            "/nix-config/",
            "/home",
            "/srv/real-home",
            "/srv/home",
            "/srv/projects",
            "/srv/git"
          ]
   in ( [], -- start widgets
        [wttrWidget], -- center widgets
        [notifications, fsMonitorWidget] -- end widgets
      )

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
-- Polybar
-- Top left: RAM XX% | SWAP XX% | CPU XX%
-- Top right: systray | network device ip |KeyboardLayout | volume |  | time

