
{-# LANGUAGE OverloadedStrings #-}
module MyTaffyBar.Bottom where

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


bottomBarWidgets :: ([TaffyIO Widget], [TaffyIO Widget], [TaffyIO Widget])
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
