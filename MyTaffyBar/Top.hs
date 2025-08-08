
{-# LANGUAGE OverloadedStrings #-}
module MyTaffyBar.Top where

import Data.Default (def)
import GI.Gtk.Objects.Widget (Widget)
import MyTaffyBar.Logging (logTopBar)
import System.Taffybar.Information.CPU
import System.Taffybar.Widget
import System.Taffybar.Widget.Battery
import System.Taffybar.Widget.CommandRunner
import System.Taffybar.Widget.DiskIOMonitor
import System.Taffybar.Widget.Generic.Graph
import System.Taffybar.Widget.Generic.PollingGraph
import System.Taffybar.Widget.Generic.PollingLabel
import System.Taffybar.Widget.Layout
import System.Taffybar.Widget.NetworkGraph
import MyTaffyBar.Mouse (mouseBatteryLevel)
import System.Taffybar.Context (TaffyIO)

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
        [batteryWidget, mouseBatteryLevel, volumeWidget, diskMonitor_1, diskMonitor_2, netGraph, cpu, sniTrayNew] -- end widgets
      )

-- Polybar
-- Top left: RAM XX% | SWAP XX% | CPU XX%
-- Top right: systray | network device ip |KeyboardLayout | volume |  | time

