module MyTaffyBar.Mouse (mouseBatteryLevel) where

import System.Process (readProcess)
import Data.List (isInfixOf, stripPrefix)
import Data.Maybe (mapMaybe)
import Data.Char (isSpace)
import qualified Data.Text as T


import GI.Gtk.Objects.Widget (Widget)
import System.Taffybar.Context (TaffyIO)
import Data.Text (pack)
import System.Taffybar.Widget.Generic.PollingLabel (pollingLabelNewWithTooltip)
import Control.Monad.IO.Class (liftIO)

trim :: String -> String
trim = f . f
  where f = reverse . dropWhile isSpace

extractField :: String -> String -> Maybe String
extractField key line =
  case stripPrefix (key ++ ":") line of
    Just rest -> Just (trim rest)
    Nothing -> Nothing

formatBatteryInfo :: IO (T.Text, Maybe T.Text)
formatBatteryInfo = do
  output <- readProcess "upower" ["-i", "/org/freedesktop/UPower/devices/battery_hidpp_battery_0"] ""
  let ls = lines output
      level = head $ mapMaybe (extractField "battery-level") ls
      rawPct = head $ mapMaybe (extractField "percentage") ls
      pct = takeWhile (/= ' ') rawPct
  return $ (T.pack ("Mouse: " ++ level), Just (T.pack pct))

mouseBatteryLevel :: TaffyIO Widget
mouseBatteryLevel = pollingLabelNewWithTooltip (60*10) formatBatteryInfo