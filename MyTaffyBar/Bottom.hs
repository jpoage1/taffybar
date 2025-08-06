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
