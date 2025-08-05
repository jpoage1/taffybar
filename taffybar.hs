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
import System.Environment (getArgs)
import Logging (logToTmpFile)

cpuCallback = do
  (_, systemLoad, totalLoad) <- cpuLoad
  return [totalLoad, systemLoad]
-- Let's start with a simple approach - just your original config but with position argument
myBarConfig :: SimpleTaffyConfig
myBarConfig =
  let cpuCfg =
        def
          { graphDataColors = [(0, 1, 0, 1), (1, 0, 1, 0.5)],
            graphLabel = Just "cpu"
          }
      clock = textClockNewWith def
      batteryWidget = batteryIconNew 
      cpu = pollingGraphNew cpuCfg 0.5 cpuCallback
      notifications = notifyAreaNew defaultNotificationConfig
      los = layoutNew def
      workspaces = workspacesNew def
  in def
      { startWidgets = [ los, workspaces ],
        endWidgets =
          [ clock
          , notifications
          , batteryWidget
          , cpu
          , sniTrayNew
          ]
      }

-- Define what widgets go on top bar
topBarWidgets = 
  let cpuCfg = def { graphDataColors = [(0, 1, 0, 1), (1, 0, 1, 0.5)], graphLabel = Just "cpu" }
      clock = textClockNewWith def
      batteryWidget = batteryIconNew 
      cpu = pollingGraphNew cpuCfg 0.5 cpuCallback
      los = layoutNew def
      workspaces = workspacesNew def
  in ( [los, workspaces]  -- start widgets
     , [clock, batteryWidget, cpu, sniTrayNew]  -- end widgets
     )

-- Define what widgets go on bottom bar
bottomBarWidgets = 
  let notifications = notifyAreaNew defaultNotificationConfig
  in ( []  -- start widgets (empty for bottom bar)
     , [notifications]  -- end widgets (just notifications)
     )

main = do
  args <- getArgs
  let (position, startWs, endWs) = case args of
        ["top"]    -> let (s, e) = topBarWidgets in (Top, s, e)
        ["bottom"] -> let (s, e) = bottomBarWidgets in (Bottom, s, e)
        _          -> let (s, e) = topBarWidgets in (Top, s, e)  -- default to top
  
  let config = def { barPosition = position, startWidgets = startWs, endWidgets = endWs }
  startTaffybar $ toTaffybarConfig config
-- Polybar
-- Top left: RAM XX% | SWAP XX% | CPU XX%
-- Top right: systray | network device ip |KeyboardLayout | volume | battery | time

-- Bottom left: workspaces
-- Bottom right: Disk space
