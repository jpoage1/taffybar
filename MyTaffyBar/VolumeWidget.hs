module MyTaffyBar.VolumeWidget where


import Graphics.UI.Gtk
import System.Process (readProcess)
import Text.Printf (printf)
import Control.Monad.IO.Class (liftIO)
import Control.Exception (catch, SomeException)
import System.Taffybar.Widget.CommandRunner
import Data.Maybe (fromMaybe)
import Text.Read (readMaybe)

-- Data type for volume state
data VolumeState = VolumeState
    { volumeLevel :: Int
    , isMuted :: Bool
    } deriving (Show, Eq)

-- Parse pamixer output to get volume state
getVolumeState :: IO VolumeState
getVolumeState = do
    volumeStr <- readProcess "pamixer" ["--get-volume"] ""
    muteStr <- readProcess "pamixer" ["--get-mute"] ""
    let volume = fromMaybe 0 (readMaybe $ filter (/= '\n') volumeStr)
        muted = "true" `elem` words muteStr
    return $ VolumeState volume muted

-- Format volume display with icon and color coding
formatVolumeDisplay :: VolumeState -> String
formatVolumeDisplay (VolumeState vol muted)
    | muted = "🔇 " ++ show vol ++ "%"
    | vol == 0 = "🔇 " ++ show vol ++ "%"
    | vol < 30 = "🔈 " ++ show vol ++ "%"
    | vol < 70 = "🔉 " ++ show vol ++ "%"
    | otherwise = "🔊 " ++ show vol ++ "%"

-- Get color based on volume level
getVolumeColor :: VolumeState -> String
getVolumeColor (VolumeState vol muted)
    | muted = "#888888"  -- Gray for muted
    | vol == 0 = "#888888"  -- Gray for zero volume
    | vol < 30 = "#ffff00"  -- Yellow for low
    | vol < 70 = "#00ff00"  -- Green for medium
    | otherwise = "#ff6600"  -- Orange for high

-- Volume control actions
volumeUp :: IO ()
volumeUp = do
    _ <- readProcess "pamixer" ["-i", "5"] ""
    return ()

volumeDown :: IO ()
volumeDown = do
    _ <- readProcess "pamixer" ["-d", "5"] ""
    return ()

toggleMute :: IO ()
toggleMute = do
    _ <- readProcess "pamixer" ["-t"] ""
    return ()

-- Create interactive volume widget
-- myVolumeWidget :: TaffyIO Widget
-- myVolumeWidget = do
--     -- Create the main container
--     hbox <- liftIO $ hBoxNew False 0

--     -- Volume down button
--     downBtn <- liftIO $ buttonNew
--     liftIO $ buttonSetLabel downBtn "🔉-"
--     liftIO $ widgetSetTooltipText downBtn (Just "Volume Down")

--     -- Volume display label
--     volumeLabel <- liftIO $ labelNew (Just "Loading...")

--     -- Volume up button
--     upBtn <- liftIO $ buttonNew
--     liftIO $ buttonSetLabel upBtn "🔊+"
--     liftIO $ widgetSetTooltipText upBtn (Just "Volume Up")

--     -- Mute toggle button
--     muteBtn <- liftIO $ buttonNew
--     liftIO $ buttonSetLabel muteBtn "🔇"
--     liftIO $ widgetSetTooltipText muteBtn (Just "Toggle Mute")

--     -- Update function for volume display
--     let updateVolumeDisplay = do
--             state <- getVolumeState `catch` (\(_ :: SomeException) -> return $ VolumeState 0 True)
--             let displayText = formatVolumeDisplay state
--                 color = getVolumeColor state
--             labelSetMarkup volumeLabel $ printf "<span color='%s'>%s</span>" color displayText

--     -- Set up button click handlers
--     liftIO $ onClicked downBtn $ do
--         volumeDown
--         updateVolumeDisplay

--     liftIO $ onClicked upBtn $ do
--         volumeUp
--         updateVolumeDisplay

--     liftIO $ onClicked muteBtn $ do
--         toggleMute
--         updateVolumeDisplay

--     -- Add click handler to the label for mute toggle
--     liftIO $ do
--         eventBox <- eventBoxNew
--         containerAdd eventBox volumeLabel
--         onButtonPressEvent eventBox $ \_ -> do
--             toggleMute
--             updateVolumeDisplay
--             return False
--         containerAdd eventBox volumeLabel

--         -- Pack widgets into container
--         boxPackStart hbox downBtn PackNatural 0
--         boxPackStart hbox eventBox PackNatural 5
--         boxPackStart hbox upBtn PackNatural 0
--         boxPackStart hbox muteBtn PackNatural 0

--     -- Initial update
--     liftIO updateVolumeDisplay

--     -- Set up periodic updates (every 2 seconds)
--     liftIO $ timeoutAdd (updateVolumeDisplay >> return True) 2000

--     -- Return the container as a widget
--     liftIO $ toWidget hbox
