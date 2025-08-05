{-# LANGUAGE OverloadedStrings #-}

import Data.Default (def)
import System.Taffybar
import System.Taffybar.Information.CPU
import System.Taffybar.SimpleConfig
import System.Taffybar.Widget
import System.Taffybar.Widget.Battery
import System.Taffybar.Widget.Generic.Graph
import System.Taffybar.Widget.Generic.PollingGraph
import System.Taffybar.Widget.FSMonitor
import System.Taffybar.Widget.DiskIOMonitor
import System.Taffybar.Widget.Layout
import System.Taffybar.Widget.NetworkGraph
import System.Taffybar.Widget.Generic.Graph
import System.Taffybar.Widget.WttrIn


cpuCallback = do
  (_, systemLoad, totalLoad) <- cpuLoad
  return [totalLoad, systemLoad]

main = do
  -- netWidget <- networkMonitorNew defaultNetFormat (Just ["eth0"])
  -- wttrWidget <- textWttrNew "http://wttr.in/London?format=3" 60
  let cpuCfg =
        def
          { graphDataColors = [(0, 1, 0, 1), (1, 0, 1, 0.5)],
            graphLabel = Just "cpu"
          }
      clock = textClockNewWith def
      batteryWidget = batteryIconNew 
      cpu = pollingGraphNew cpuCfg 0.5 cpuCallback
      notifications = notifyAreaNew defaultNotificationConfig
      -- fsMonitorWidget = fsMonitorNew 10 ["/"
      --   , "/nix-config/"
      --   , "/home"
      --   , "/srv/real-home"
      --   , "/srv/home"]
      -- diskMonitor_1 = dioMonitorNew def 1.0 "sda"
      -- diskMonitor_2 = dioMonitorNew def 1.0 "sdb"
      -- netGraph = networkGraphNew defaultGraphConfig (Just ["wlp3s0"])
      -- fullCfg = defaultNetworkGraphConfig { interfacesFilter = (== "wlp3s0") }
      -- netGraph_2 = networkGraphNewWith fullCfg
      los = layoutNew def
      workspaces = workspacesNew def
      simpleConfig =
        def
          { startWidgets =
              [ los
                , workspaces
              ],
            endWidgets = [
              clock
              , notifications
              , batteryWidget
              , cpu
              -- , netGraph
              -- , netGraph_2
              , sniTrayNew
              -- , diskMonitor_1
              -- , diskMonitor_2
              -- , fsMonitorWidget
            ]
          }
  simpleTaffybar simpleConfig


-- Polybar
-- Top left: RAM XX% | SWAP XX% | CPU XX%
-- Top right: systray | network device ip |KeyboardLayout | volume | battery | time

-- Bottom left: workspaces
-- Bottom right: Disk space