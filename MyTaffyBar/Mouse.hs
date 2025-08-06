module MyTaffyBar.Mouse (mouseBatteryLevel) where

import System.Process (readProcess)
import Data.List (isInfixOf, stripPrefix)
import Data.Maybe (mapMaybe)
import Data.Char (isSpace)

trim :: String -> String
trim = f . f
  where f = reverse . dropWhile isSpace

extractField :: String -> String -> Maybe String
extractField key line =
  case stripPrefix (key ++ ":") line of
    Just rest -> Just (trim rest)
    Nothing -> Nothing

formatBatteryInfo :: IO String
formatBatteryInfo = do
  output <- readProcess "upower" ["-i", "/org/freedesktop/UPower/devices/battery_hidpp_battery_0"] ""
  let ls = lines output
      level = head $ mapMaybe (extractField "battery-level") ls
      rawPct = head $ mapMaybe (extractField "percentage") ls
      pct = takeWhile (/= ' ') rawPct
  return $ "Mouse: " ++ level ++ " (" ++ pct ++ ")"

mouseBatteryLevel :: IO ()
mouseBatteryLevel = formatBatteryInfo >>= putStrLn