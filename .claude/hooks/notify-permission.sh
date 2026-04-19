#!/bin/bash
# ~/.claude/hooks/notify-permission.sh
# Fires when Claude needs permission or is waiting for input (Notification event)
# Uses afplay for sound — no notification permission required
# Receives: permission_prompt | idle_prompt via notification_type field

INPUT=$(cat)
NOTIF_TYPE=$(echo "$INPUT" | jq -r '.notification_type // "unknown"')

if [ "$NOTIF_TYPE" = "permission_prompt" ]; then
  # Distinct urgent sound for permission requests
  afplay /System/Library/Sounds/Glass.aiff
else
  # Softer sound for idle/awaiting input
  afplay /System/Library/Sounds/Ping.aiff
fi
