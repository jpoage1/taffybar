
{-# LANGUAGE OverloadedStrings #-}
module MyTaffyBar.Top where

import Data.Default (def)
import GI.Gtk.Objects.Widget (Widget)
import MyTaffyBar.Logging (logTopBar)
-- import MyTaffyBar.VolumeWidget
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


import System.Taffybar.Widget.DiskIOMonitor
import System.Taffybar.Widget.Generic.Graph (defaultGraphConfig)

import System.Taffybar.Information.Memory
import System.Taffybar.Widget.Generic.PollingGraph (pollingGraphNew)
import System.Taffybar.Widget.CommandRunner

import qualified Data.Text as T
import System.Process (readProcess)

import Control.Monad.IO.Class (MonadIO)
import Data.Text (Text, pack)
import Graphics.X11.Xlib
import Graphics.X11.Xlib.Extras
import Data.Bits

import Data.Text ( isInfixOf)

-- Function to check Caps Lock state
capsLockState :: IO Text
capsLockState = do
    output <- readProcess "xset" ["q"] ""
    let on = "Caps Lock:   on"
    return $ if pack on `isInfixOf` pack output
             then "CAPS ON"
             else ""

-- Create the polling label widget
capsLockWidget :: MonadIO m => m Widget
capsLockWidget = pollingLabelNew 1 capsLockState

-- Memory graph configuration
memGraphCfg :: Text -> GraphConfig
memGraphCfg label = def
  { graphLabel = Just label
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

swapGraph :: TaffyIO Widget
swapGraph = pollingGraphNew (memGraphCfg "swap") 1.0 $ do
    mem <- parseMeminfo
    return [ memorySwapUsed mem / memorySwapTotal mem ]


memGraph :: TaffyIO Widget
memGraph = pollingGraphNew (memGraphCfg "mem") 1.0 $ do
    mem <- parseMeminfo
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


getKeyboardLayout :: IO T.Text
getKeyboardLayout = do
    output <- readProcess "bash" ["-c", "setxkbmap -query | awk '/layout/{l=$2} /variant/{v=$2} END{if(v==\"\") v=\"default\"; printf \"%s:%s\", l, v}'"] ""
    let (layout, variant) = case T.splitOn ":" (T.pack output) of
                              [l,v] -> (l,v)
                              [l]   -> (l,"default")
                              _     -> ("unk","unk")
    return $ T.concat ["<span foreground='lightblue'>⌨ ", layout, ":", variant, "</span>"]

keyboardLayoutWidget :: TaffyIO Widget
keyboardLayoutWidget = pollingLabelNew 1.0 getKeyboardLayout

myVolumeWidget :: TaffyIO Widget
myVolumeWidget = commandRunnerNew
    0.5  -- Update every 2 seconds
    "bash"
    ["-c", volumeScript]
    "<span color='#888888'>🔇 N/A</span>"
  where
    volumeScript = unlines
        [ "VOL=$(pamixer --get-volume 2>/dev/null || echo '0')"
        , "MUTED=$(pamixer --get-mute 2>/dev/null || echo 'false')"
        , "if [ \"$MUTED\" = \"true\" ] || [ \"$VOL\" = \"0\" ]; then"
        , "    echo \"<span color='#888888'>🔇 ${VOL}%</span>\""
        , "elif [ \"$VOL\" -lt 30 ]; then"
        , "    echo \"<span color='#ffff00'>🔈 ${VOL}%</span>\""
        , "elif [ \"$VOL\" -lt 70 ]; then"
        , "    echo \"<span color='#00ff00'>🔉 ${VOL}%</span>\""
        , "else"
        , "    echo \"<span color='#ff6600'>🔊 ${VOL}%</span>\""
        , "fi"
        ]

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
      volumeWidget = myVolumeWidget

      workspaces = workspacesNew def
   in ( [
        workspaces
        , los], -- start widgets
        [clock], -- center widgets
        [
            -- batteryWidget
        diskMonitor_sdb
        , diskMonitor_sda
        , myNetGraph
        , memGraph
        , swapGraph
        , cpu
        , keyboardLayoutWidget
        , mouseBatteryLevel
        , volumeWidget
        , sniTrayNew
        , capsLockWidget] -- end widgets
      )

-- Polybar
-- Top left: RAM XX% | SWAP XX% | CPU XX%
-- Top right: systray | network device ip |KeyboardLayout | volume |  | time

