#!/usr/bin/env bash
#
# macOS preferences. Each setting is written only when it differs.

set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/lib.sh

CHANGED=0

# set_default <domain> <key> <type> <value>
function set_default {
  local domain="$1" key="$2" type="$3" value="$4" want current

  if [ "$type" = "-bool" ]; then
    if [ "$value" = "true" ]; then want=1; else want=0; fi
  else
    want="$value"
  fi

  current="$(defaults read "$domain" "$key" 2>/dev/null || echo "<unset>")"
  CHANGED=0
  if [ "$current" != "$want" ]; then
    run defaults write "$domain" "$key" "$type" "$value"
    CHANGED=1
  fi
}

# Enable full keyboard access for all controls
# (e.g. enable Tab in modal dialogs)
set_default NSGlobalDomain AppleKeyboardUIMode -int 3

# Disable press-and-hold for keys in favor of key repeat.
set_default NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Set a blazingly fast keyboard repeat rate
set_default NSGlobalDomain KeyRepeat -int 1
set_default NSGlobalDomain InitialKeyRepeat -int 15

# Use AirDrop over every interface. srsly this should be a default.
set_default com.apple.NetworkBrowser BrowseAllInterfaces -bool true

# Show the ~/Library folder.
if ls -lOd ~/Library | grep -q hidden; then
  run chflags nohidden ~/Library
fi

# Set the Finder prefs for showing a few different volumes on the Desktop.
set_default com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
set_default com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Expand save panel by default
set_default NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
set_default NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
set_default NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
set_default NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk (not to iCloud) by default
set_default NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Automatically quit printer app once the print jobs complete
set_default com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Avoid creating .DS_Store files on network or USB volumes
set_default com.apple.desktopservices DSDontWriteNetworkStores -bool true
set_default com.apple.desktopservices DSDontWriteUSBStores -bool true

# Don't automatically insert a period when you type two spaces
set_default NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false

# Don’t show recent applications in Dock
set_default com.apple.dock show-recents -bool false
if [ "$CHANGED" = "1" ]; then
  run killall Dock
fi
