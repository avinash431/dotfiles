#!/bin/bash
# ~/.claude/hooks/notify-stop.sh
# Fires when Claude completes a task (Stop event)
# Uses afplay for sound — no notification permission required

afplay /System/Library/Sounds/Hero.aiff
