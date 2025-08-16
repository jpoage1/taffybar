module MyTaffyBar.Bottom where

import GI.Gtk.Objects.Widget (Widget)
import MyTaffyBar.Logging (logToTmpFile)
import System.Taffybar.Widget
import System.Taffybar.Widget.CommandRunner
import System.Taffybar.Widget.FSMonitor
import System.Taffybar.Widget.WttrIn
import System.Taffybar.Context (TaffyIO)


bottomBarWidgets :: ([TaffyIO Widget], [TaffyIO Widget], [TaffyIO Widget])
bottomBarWidgets =
  let wttrWidget = textWttrNew "http://wttr.in/Panama_City_Florida?format=4&u" 60
    --   notifications = notifyAreaNew defaultNotificationConfig
      fsMonitorWidgetLeft =
        fsMonitorNew
          10 -- refresh rate
          [ "/home",
            "/srv/real-home",
            "/srv/home"
          ]
      fsMonitorWidgetRight =
        fsMonitorNew
          10 -- refresh rate
          [ "/",
            "/nix-config/",
            "/mnt/boot",
            "/srv/projects",
            "/srv/git"
          ]
   in ( [fsMonitorWidgetLeft], -- start widgets
        [wttrWidget], -- center widgets
        [
         --notifications,
         fsMonitorWidgetRight] -- end widgets
      )
