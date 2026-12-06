#!/bin/zsh
# Installs the First Light theme into Paradev and the job that keeps the right sidebar open.
# Usage: ./install.sh [--no-sidebar] [--light | --dark | --system]
set -e
DIR=${0:A:h}
CLI=~/.paradev/bin/superset
LABEL=com.paradev-kit.sidebar-open
SHARE=~/.local/share/paradev-kit
PLIST=~/Library/LaunchAgents/$LABEL.plist
MODE=system SIDEBAR=1
for a in "$@"; do case $a in
  --no-sidebar) SIDEBAR=0 ;; --light) MODE=light ;; --dark) MODE=dark ;; --system) MODE=system ;;
  *) print -u2 "unknown option: $a"; exit 2 ;;
esac; done

[[ -x $CLI ]] || { print -u2 "Paradev's CLI isn't at $CLI. Install Paradev, open it once, then rerun."; exit 1; }
V=$(defaults read /Applications/Superset.app/Contents/Info CFBundleShortVersionString 2>/dev/null || echo 0)
if [[ $(printf '%s\n2.0.11\n' $V | sort -V | head -1) != 2.0.11 ]]; then
  print "Note: Paradev $V ignores theme CSS before 2.0.11. The colors apply now; the sidebar changes"
  print "      (compact rows, counts, New and Search in the rail) appear once Paradev updates."
fi

$CLI settings theme import $DIR/first-light.paradev.json >/dev/null
case $MODE in
  system) $CLI settings theme set system --system-light first-light-light --system-dark first-light-dark >/dev/null ;;
  *) $CLI settings theme set first-light-$MODE >/dev/null ;;
esac
print "Theme: First Light ($MODE)."

if (( SIDEBAR )); then
  # launchd can't read ~/Desktop or ~/Documents, so the job runs from a copy here.
  mkdir -p $SHARE ~/Library/LaunchAgents && cp $DIR/bin/sidebar-keep-open $SHARE/ && chmod +x $SHARE/sidebar-keep-open
  cat > $PLIST <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$LABEL</string>
<key>ProgramArguments</key><array><string>$SHARE/sidebar-keep-open</string></array>
<key>StartInterval</key><integer>120</integer>
<key>RunAtLoad</key><true/>
<key>StandardOutPath</key><string>/tmp/$LABEL.log</string>
<key>StandardErrorPath</key><string>/tmp/$LABEL.log</string>
</dict></plist>
P
  launchctl bootout gui/$(id -u)/$LABEL 2>/dev/null || true
  launchctl bootstrap gui/$(id -u) $PLIST
  if $CLI ws list --local --quiet >/dev/null 2>&1; then
    print "Sidebar job: loaded. It opens the right sidebar in each workspace within 2 minutes."
  else
    print "Sidebar job: loaded, but the Paradev CLI isn't signed in. Run: $CLI auth login"
  fi
fi
