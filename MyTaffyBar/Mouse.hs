module MyTaffyBar.Mouse (mouseBatteryLevel) where

import System.Process (readProcess)
import Data.List (isInfixOf, stripPrefix)
import Data.Maybe (mapMaybe)
import Data.Char (isSpace)
import qualified Data.Text as T
import Data.List (uncons)


import GI.Gtk.Objects.Widget (Widget)
import System.Taffybar.Context (TaffyIO)
import Data.Text (pack)
import System.Taffybar.Widget.Generic.PollingLabel (pollingLabelNewWithTooltip)
import Control.Monad.IO.Class (liftIO)
import MyTaffyBar.Logging (logTopBar)
import qualified GI.Gtk as Gtk


trim :: String -> String
trim = f . f
  where f = reverse . dropWhile isSpace

extractField :: String -> String -> Maybe String
extractField key line =
  case break (== ':') line of
    (k, ':' : rest) | trim k == key -> Just $ trim $ takeWhile (/= '(') rest
    _ -> Nothing

formatBatteryInfo :: IO (T.Text, Maybe T.Text)
formatBatteryInfo = do
  output <- readProcess "upower" ["-i", "/org/freedesktop/UPower/devices/battery_hidpp_battery_0"] ""
  logTopBar "Read battery info using upower"
  logTopBar output

  let ls = lines output
      batteryLevels = mapMaybe (extractField "battery-level") ls
      mbLevel = fmap fst $ uncons batteryLevels
      percentages = mapMaybe (extractField "percentage") ls
      mbRawPct = fmap fst $ uncons percentages
      mbPct = fmap (takeWhile (/= ' ')) mbRawPct

  logTopBar ("Parsed battery-levels: " ++ show batteryLevels)
  logTopBar ("Parsed percentages: " ++ show percentages)

  let levelText = case mbLevel of
                    Just lvl -> T.pack ("\xf8cc " ++ lvl)
                    Nothing -> T.pack "\xf8cc unavailable"
      pctText = fmap T.pack mbPct

  logTopBar ("Final levelText: " ++ T.unpack levelText)
  logTopBar ("Final pctText: " ++ show pctText)

  return (levelText, pctText)


-- mouseBatteryLevel :: TaffyIO Widget
-- mouseBatteryLevel = pollingLabelNewWithTooltip (60*10) formatBatteryInfo

mouseBatteryLevel :: TaffyIO Widget
mouseBatteryLevel = do
  w <- pollingLabelNewWithTooltip (60*10) formatBatteryInfo
  Gtk.widgetSetName w (T.pack "mouse-icon")
  return w
