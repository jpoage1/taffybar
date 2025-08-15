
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
import System.Taffybar.Widget (networkGraphNewWith, defaultNetworkGraphConfig)
import System.Taffybar.Widget.Text.NetworkMonitor (defaultNetFormat)
import System.Taffybar.Widget.Generic.PollingGraph
import Data.Text (pack)


import System.Taffybar.Widget.DiskIOMonitor
import System.Taffybar.Widget.Generic.Graph (defaultGraphConfig)

import System.Taffybar.Information.Memory
import System.Taffybar.Widget.Generic.PollingGraph (pollingGraphNew)

-- Memory graph configuration
memGraphCfg :: GraphConfig
memGraphCfg = def
  { graphLabel = Just "mem"
  , graphWidth = 50
  , graphDataColors =
        [ (1.0, 0.0, 0.0, 1.0)  -- red for used memory
        , (0.0, 1.0, 0.0, 1.0)  -- green for free memory
        , (0.0, 0.0, 1.0, 1.0)  -- blue for cache
        , (1.0, 1.0, 0.0, 1.0)  -- yellow for buffers
        ]
  , graphBackgroundColor = (0,0,0,1)
  , graphBorderWidth = 0
  , graphPadding = 0
  }

memGraph :: TaffyIO Widget
memGraph = pollingGraphNew memGraphCfg 1.0 $ do
    mem <- parseMeminfo       -- IO MemoryInfo
    return [ memoryUsed mem / memoryTotal mem
       , memoryFree mem / memoryTotal mem
       , memoryCache mem / memoryTotal mem
       , memoryBuffer mem / memoryTotal mem
       ]

diskGraphCfg :: String -> GraphConfig
diskGraphCfg label = defaultGraphConfig
      { graphBackgroundColor = (0, 0, 0, 1)
      , graphBorderWidth     = 0
      , graphWidth           = 50
      , graphDataColors      = [(0, 1, 0, 1), (1, 0, 0, 1)]
      , graphPadding         = 0
      , graphLabel = Just (pack label)
      }

diskMonitor :: String -> TaffyIO Widget
diskMonitor device = dioMonitorNew (diskGraphCfg device) 1.0 device

myNetCfg :: String -> NetworkGraphConfig
myNetCfg interface = do
    let label = Just (pack interface)
    defaultNetworkGraphConfig
      { networkGraphGraphConfig = defaultGraphConfig
          { graphBackgroundColor = (0, 0, 0, 1)
          , graphBorderWidth     = 0
          , graphWidth           = 50
          , graphDataColors      = [(0, 1, 0, 1), (1, 0, 0, 1)]
          , graphPadding         = 0
          , graphLabel           = label
          }
      , interfacesFilter = (== interface)
      }

cpuCallback = do
  (_, systemLoad, totalLoad) <- cpuLoad
  return [totalLoad, systemLoad]

volumeWidget :: TaffyIO Widget
volumeWidget = commandRunnerNew
    2 -- Polling every 2 seconds
    "pamixer" -- Command
    ["--get-volume-human"] -- Arguments
    "N/A" -- Fallback on error

topBarWidgets :: ([TaffyIO Widget], [TaffyIO Widget], [TaffyIO Widget])
topBarWidgets = do
  let cpuCfg =
        def
          { graphDataColors = [(0, 1, 0, 1), (1, 0, 1, 0.5)],
            graphLabel = Just "cpu"
          }
      clock = textClockNewWith def
      batteryWidget = batteryIconNew
      cpu = pollingGraphNew cpuCfg 0.5 cpuCallback
      los = layoutNew def
      diskMonitor_sda = diskMonitor "sda"
      diskMonitor_sdb = diskMonitor "sdb"
      myNetGraph = networkGraphNewWith $ myNetCfg "wlp3s0"

      workspaces = workspacesNew def
   in ( [los, workspaces], -- start widgets
        [clock], -- center widgets
        [
            -- batteryWidget
        mouseBatteryLevel
        -- , volumeWidget
        , diskMonitor_sdb
        , diskMonitor_sda
        , myNetGraph
        , memGraph
        , cpu
        , sniTrayNew] -- end widgets
      )

-- Polybar
-- Top left: RAM XX% | SWAP XX% | CPU XX%
-- Top right: systray | network device ip |KeyboardLayout | volume |  | time

