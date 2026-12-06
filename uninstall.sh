#!/bin/zsh
# Removes the sidebar job and the First Light themes, and switches Paradev back to its own theme.
CLI=~/.paradev/bin/superset LABEL=com.paradev-kit.sidebar-open
launchctl bootout gui/$(id -u)/$LABEL 2>/dev/null
rm -f ~/Library/LaunchAgents/com.paradev-kit.sidebar-open.plist
rm -rf ~/.local/share/paradev-kit ~/.local/state/paradev-kit
$CLI settings theme set system --system-light light --system-dark dark >/dev/null 2>&1
$CLI settings theme remove first-light-light >/dev/null 2>&1
$CLI settings theme remove first-light-dark >/dev/null 2>&1
print "Removed the sidebar job and the First Light themes."
