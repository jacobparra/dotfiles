#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "utils.sh"

###################################################################

print_title "macOS preferences"

# On a managed Mac, IT profiles win over these: `defaults write` still
# succeeds, the managed value just takes precedence.

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_subtitle "Dock"

execute \
    "defaults write com.apple.dock autohide -bool true && \
     defaults write com.apple.dock show-recents -bool false" \
    "Auto-hide, no recent apps"

# 1 means no action; the default (14) opens a Quick Note.
execute \
    "defaults write com.apple.dock wvous-br-corner -int 1 && \
     defaults write com.apple.dock wvous-br-modifier -int 0" \
    "No hot corner bottom-right"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_subtitle "Finder"

# The view style only applies to folders without a view of their own.
execute \
    "defaults write com.apple.finder FXPreferredViewStyle -string Nlsv" \
    "List view"

execute \
    "defaults write com.apple.finder NewWindowTarget -string PfHm && \
     defaults write com.apple.finder NewWindowTargetPath -string file://$HOME/" \
    "New windows open in the home folder"

execute \
    "defaults write NSGlobalDomain AppleShowAllExtensions -bool true && \
     defaults write com.apple.finder ShowPathbar -bool true && \
     defaults write com.apple.finder _FXSortFoldersFirst -bool true" \
    "Show extensions and path bar, folders first"

execute \
    "defaults write com.apple.finder ShowStatusBar -bool true && \
     defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false" \
    "Show status bar, no warning when changing an extension"

execute \
    "defaults write com.apple.finder ShowRecentTags -bool false" \
    "No Tags section in the sidebar"

execute \
    "chflags nohidden $HOME/Library" \
    "Show ~/Library"

execute \
    "defaults write com.apple.finder FXDefaultSearchScope -string SCcf" \
    "Search the current folder"

# List view already sorts by name by default. Icon views (the desktop
# included) default to no arrangement; arranging by name also keeps the
# icons snapped to the grid. The nested keys may not exist yet on a fresh
# Mac, hence Add when Set fails (Add errors on existing parents are fine).
finder_arrange_icons_by_name() {
    local -r plist="$HOME/Library/Preferences/com.apple.finder.plist"
    local view=""

    for view in StandardViewSettings FK_StandardViewSettings DesktopViewSettings; do
        /usr/libexec/PlistBuddy -c "Set :$view:IconViewSettings:arrangeBy name" "$plist" 2> /dev/null \
            || {
                /usr/libexec/PlistBuddy -c "Add :$view dict" "$plist" 2> /dev/null
                /usr/libexec/PlistBuddy -c "Add :$view:IconViewSettings dict" "$plist" 2> /dev/null
                /usr/libexec/PlistBuddy -c "Add :$view:IconViewSettings:arrangeBy string name" "$plist"
            }
    done
}

execute \
    "finder_arrange_icons_by_name" \
    "Icon views and desktop arranged by name (snapped to grid)"

execute \
    "defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true && \
     defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true" \
    "No .DS_Store on network and USB drives"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_subtitle "Keyboard and text"

# Takes effect after logging out.
execute \
    "defaults write NSGlobalDomain KeyRepeat -int 2 && \
     defaults write NSGlobalDomain InitialKeyRepeat -int 15" \
    "Fast key repeat"

# Keeps the layout chosen during setup (Latin American) and adds U.S.
# (layout ID 0) unless it's already there. Takes effect after logging out.
add_us_keyboard_layout() {
    defaults read com.apple.HIToolbox AppleEnabledInputSources 2> /dev/null \
        | grep -q '"KeyboardLayout ID" = 0;' \
        && return

    defaults write com.apple.HIToolbox AppleEnabledInputSources -array-add \
        '<dict>
            <key>InputSourceKind</key><string>Keyboard Layout</string>
            <key>KeyboardLayout ID</key><integer>0</integer>
            <key>KeyboardLayout Name</key><string>U.S.</string>
        </dict>'
}

execute \
    "add_us_keyboard_layout" \
    "U.S. keyboard layout"

execute \
    "defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false && \
     defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false" \
    "No auto-capitalization, no period on double space"

# Web views (Safari, Electron apps) read their own key.
execute \
    "defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false && \
     defaults write NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool false" \
    "No autocorrect"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_subtitle "Trackpad, appearance, screenshots"

# Tap to click: built-in and Bluetooth trackpads, plus the login screen.
execute \
    "defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true && \
     defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true && \
     defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1" \
    "Tap to click"

# Force click opens Look Up (the dictionary popover). The other trigger, the
# three-finger tap, is already off by default.
execute \
    "defaults write NSGlobalDomain com.apple.trackpad.forceClick -bool false" \
    "No Look Up on force click"

execute \
    "defaults write NSGlobalDomain com.apple.trackpad.scaling -float 1 && \
     defaults write NSGlobalDomain com.apple.mouse.scaling -float 1" \
    "Faster trackpad and mouse tracking"

execute \
    "defaults write NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically -bool true" \
    "Light/dark appearance follows the time of day"

execute \
    "defaults write com.apple.screencapture location -string $HOME/Downloads" \
    "Screenshots go to Downloads"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_subtitle "Window tiling"

# macOS tiling clashes with Rectangle's snap areas.
execute \
    "defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false && \
     defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false && \
     defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool false" \
    "No macOS tiling (edge drag, top edge, Option key)"

# The top edge goes to Rectangle's center two thirds, so maximizing is a
# double-click on the title bar.
execute \
    "defaults write NSGlobalDomain AppleActionOnDoubleClick -string Fill" \
    "Double-click on a title bar fills the screen"

# Snap areas only, no keyboard shortcuts. Rectangle overwrites its prefs on
# quit, hence quitting it first.
#
# Landscape snap areas, as {position: action}. Positions: 1-3 top corners
# and edge, 4/5 left/right edges, 6-8 bottom. Action 84 is center two
# thirds and 15/16/13/14 the four quarters; compound -2/-3 are halves
# (top/bottom near the corners) and -4 is thirds along the bottom edge.
configure_rectangle() {
    local -r domain="com.knollsoft.Rectangle"
    local action=""

    osascript -e 'quit app "Rectangle"' 2> /dev/null

    # An empty dict overrides the built-in default shortcut.
    for action in leftHalf rightHalf topHalf bottomHalf \
                  topLeft topRight bottomLeft bottomRight \
                  firstThird centerThird lastThird \
                  firstTwoThirds centerTwoThirds lastTwoThirds \
                  maximize maximizeHeight larger smaller center restore \
                  previousDisplay nextDisplay; do
        defaults write "$domain" "$action" -dict
    done

    defaults write "$domain" landscapeSnapAreas -string \
        '[2,{"action":84},5,{"compound":-3},1,{"action":15},3,{"action":16},8,{"action":14},4,{"compound":-2},6,{"action":13},7,{"compound":-4}]'
}

execute \
    "configure_rectangle" \
    "Rectangle: snap areas, no shortcuts (top edge: center two thirds)"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_subtitle "Menu bar"

# Per-host keys; 18 means always show in the menu bar.
execute \
    "defaults -currentHost write com.apple.controlcenter Bluetooth -int 18 && \
     defaults -currentHost write com.apple.controlcenter Sound -int 18 && \
     defaults -currentHost write com.apple.controlcenter WiFi -int 18" \
    "Always show Bluetooth, Sound and Wi-Fi"

execute \
    "defaults write com.apple.TextInputMenu visible -bool true" \
    "Show the keyboard input menu"

execute \
    "defaults write NSGlobalDomain AppleICUForce24HourTime -bool true" \
    "24-hour clock"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

execute \
    "killall Dock Finder SystemUIServer ControlCenter" \
    "Restart Dock, Finder, SystemUIServer and ControlCenter"

print_warning "Key repeat and trackpad changes apply after logging out."

# Sidebar favorites live in a TCC-protected binary file, not in defaults.
print_warning "Drag ~/Code to the Finder sidebar favorites by hand."
