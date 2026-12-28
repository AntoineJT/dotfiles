#!/bin/sh
# Generate ~/Library/LaunchAgents/<label>.plist from <label>.plist.in and (re)load it.
# launchd expands neither ~ nor $HOME, hence the template. Reloads only when the
# plist changed or the agent is not loaded: bootout returns before the unload ends,
# and a bootstrap right after it can fail with "5: Input/output error".
set -eu
label=$1
dir=$(cd "$(dirname "$0")" && pwd)
plist=$HOME/Library/LaunchAgents/$label.plist
domain=gui/$(id -u)
new=$(mktemp)
trap 'rm -f "$new"' EXIT
sed "s|@HOME@|$HOME|g" "$dir/$label.plist.in" > "$new"

if cmp -s "$new" "$plist" && launchctl print "$domain/$label" >/dev/null 2>&1; then
  echo "$label: already loaded and up to date"
  exit 0
fi
launchctl bootout "$domain/$label" 2>/dev/null || true
mkdir -p "$(dirname "$plist")"  # absent on a new account
cp "$new" "$plist"
for _ in 1 2 3 4 5; do
  launchctl bootstrap "$domain" "$plist" 2>/dev/null && { echo "$label: loaded"; exit 0; }
  sleep 1
done
launchctl bootstrap "$domain" "$plist"  # last try, with its error shown
