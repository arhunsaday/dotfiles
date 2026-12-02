#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Toggle Lid Sleep
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 💻
# @raycast.packageName System

# Documentation:
# @raycast.description Toggles pmset disablesleep, which keeps the Mac awake with the lid closed. It blocks all system sleep, not only lid sleep.
# @raycast.author asaday
# @raycast.authorURL https://raycast.com/asaday

password=$(security find-generic-password -w -s 'Sudo password' -a 'sudo')

sleep_disabled=$(pmset -g | awk '/SleepDisabled/ {print $2}')

if [ "$sleep_disabled" = "1" ]; then
  target=0
else
  target=1
fi

if ! printf '%s\n' "$password" | sudo -S -p '' pmset -a disablesleep "$target" 2>/dev/null; then
  echo "Failed to change sleep setting"
  exit 1
fi

final=$(pmset -g | awk '/SleepDisabled/ {print $2}')

if [ "$final" != "$target" ]; then
  echo "Toggle did not apply: SleepDisabled is still ${final:-unknown}"
  exit 1
fi

if [ "$final" = "1" ]; then
  echo "Awake with lid closed (sleep disabled)"
else
  echo "Normal sleep (lid closed sleeps the Mac)"
fi
