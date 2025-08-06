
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

-- import MyTaffyBar.Top

cpuCallback = do
  (_, systemLoad, totalLoad) <- cpuLoad
  return [totalLoad, systemLoad]

topBarWidgets :: ([TaffyIO Widget], [TaffyIO Widget], [TaffyIO Widget])
topBarWidgets =
  let cpuCfg =
        def
          { graphDataColors = [(0, 1, 0, 1), (1, 0, 1, 0.5)],
            graphLabel = Just "cpu"
          }
      clock = textClockNewWith def
      batteryWidget = batteryIconNew
      cpu = pollingGraphNew cpuCfg 0.5 cpuCallback
      los = layoutNew def
      diskMonitor_1 = dioMonitorNew def 1.0 "sda"
      diskMonitor_2 = dioMonitorNew def 1.0 "sdb"
      workspaces = workspacesNew def
      netWidget = networkMonitorNew defaultNetFormat (Just ["wlp3s0"])
      netGraph = networkGraphNew defaultGraphConfig (Just ["wlp3s0"])
      -- fullCfg = defaultNetworkGraphConfig { interfacesFilter = (== "wlp3s0") }
      -- netGraph_2 = networkGraphNewWith fullCfg
      volumeWidget =
        commandRunnerNew
          2 -- Polling every 2 seconds
          "pamixer" -- Command
          ["--get-volume-human"] -- Arguments
          "N/A" -- Fallback on error
   in ( [los, workspaces], -- start widgets
        [clock], -- center widgets
        [batteryWidget, volumeWidget, diskMonitor_1, diskMonitor_2, netGraph, cpu, sniTrayNew] -- end widgets
      )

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

