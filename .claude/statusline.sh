#!/bin/bash
# ~/.claude/statusline.sh
# Claude Code statusline — optimised for Pro plan (pay-per-token)
# Requires: jq, git

input=$(cat)

# ── Colors ────────────────────────────────────────────────────────────────────
GREEN=$'\033[32m'
YELLOW=$'\033[33m'
ORANGE=$'\033[38;5;208m'
RED=$'\033[91m'
CYAN=$'\033[36m'
MAGENTA=$'\033[35m'
BOLD=$'\033[1m'
BLINK=$'\033[5m'
RESET=$'\033[0m'

# ── Model ─────────────────────────────────────────────────────────────────────
MODEL=$(echo "$input" | jq -r '.model.display_name // "Unknown"')

# ── Git branch (uses workspace.current_dir for worktree accuracy) ─────────────
WORK_DIR=$(echo "$input" | jq -r '.workspace.current_dir // ""')
BRANCH_STR=""
if [ -n "$WORK_DIR" ]; then
  BRANCH=$(git -C "$WORK_DIR" branch --show-current 2>/dev/null)
  [ -n "$BRANCH" ] && BRANCH_STR=" | ⎇ ${CYAN}${BRANCH}${RESET}"
fi

# ── Tokens & context %  (Pro: warn early — every token costs) ─────────────────
ITOK=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
OTOK=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
ITOK_FMT=$(awk -v n="$ITOK" 'BEGIN { if (n >= 1000) printf "%dk", n/1000; else printf "%d", n }')
OTOK_FMT=$(awk -v n="$OTOK" 'BEGIN { if (n >= 1000) printf "%dk", n/1000; else printf "%d", n }')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | awk '{printf "%d", $1}')

# Tighter thresholds for Pro: orange at 60%, red at 75%
if   [ "$PCT" -lt 50 ]; then PCT_COLOR="$GREEN"
elif [ "$PCT" -lt 60 ]; then PCT_COLOR="$YELLOW"
elif [ "$PCT" -lt 75 ]; then PCT_COLOR="$ORANGE"
else PCT_COLOR="$RED"; fi

# Compaction warning at 75%+ (earlier than Max — compaction reruns cost money)
COMPACT_WARN=""
if [ "$PCT" -ge 75 ]; then
  COMPACT_WARN=" ${BLINK}${RED}⚠ COMPACT${RESET}"
fi

# ── Cost (4 decimal places — Pro sessions can be sub-cent, 3dp loses signal) ──
COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
COST_FMT=$(awk -v c="$COST" 'BEGIN {printf "$%.4f", c}')

# ── Lines changed ─────────────────────────────────────────────────────────────
LINES_ADDED=$(echo "$input" | jq -r '.cost.total_lines_added // 0')
LINES_REMOVED=$(echo "$input" | jq -r '.cost.total_lines_removed // 0')
LINES_STR=""
if [ "$LINES_ADDED" -gt 0 ] || [ "$LINES_REMOVED" -gt 0 ]; then
  LINES_STR=" | ${GREEN}+${LINES_ADDED}${RESET}/${RED}-${LINES_REMOVED}${RESET}"
fi

# ── 5-hour rate limit (Pro: tighter thresholds — yellow at 40%, red at 70%) ───
RESET_5H_STR=""
RESETS_5H=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // 0')
RATE_5H_PCT=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // 0' | awk '{printf "%d", $1}')

if [ "$RESETS_5H" -gt 0 ] 2>/dev/null; then
  NOW=$(date +%s)
  DIFF=$(( RESETS_5H - NOW ))
  if [ "$DIFF" -gt 0 ]; then
    HRS=$(( DIFF / 3600 ))
    MINS=$(( (DIFF % 3600) / 60 ))
    if   [ "$RATE_5H_PCT" -lt 40 ]; then R5_COLOR="$GREEN"
    elif [ "$RATE_5H_PCT" -lt 70 ]; then R5_COLOR="$YELLOW"
    else R5_COLOR="$RED"; fi
    RESET_5H_STR=" | 5h ${R5_COLOR}${RATE_5H_PCT}%${RESET} ⏱ ${HRS}h${MINS}m"
  else
    RESET_5H_STR=" | 5h ${GREEN}resetting…${RESET}"
  fi
fi

# ── 7-day rate limit (Pro: yellow at 40%, red at 70%) ────────────────────────
RESET_7D_STR=""
RESETS_7D=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // 0')
RATE_7D_PCT=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // 0' | awk '{printf "%d", $1}')

if [ "$RESETS_7D" -gt 0 ] 2>/dev/null; then
  NOW=$(date +%s)
  DIFF7=$(( RESETS_7D - NOW ))
  if [ "$DIFF7" -gt 0 ]; then
    DAYS=$(( DIFF7 / 86400 ))
    HRS7=$(( (DIFF7 % 86400) / 3600 ))
    if   [ "$RATE_7D_PCT" -lt 40 ]; then R7_COLOR="$GREEN"
    elif [ "$RATE_7D_PCT" -lt 70 ]; then R7_COLOR="$YELLOW"
    else R7_COLOR="$RED"; fi
    RESET_7D_STR=" | 7d ${R7_COLOR}${RATE_7D_PCT}%${RESET} ⏱ ${DAYS}d${HRS7}h"
  else
    RESET_7D_STR=" | 7d ${GREEN}resetting…${RESET}"
  fi
fi

# ── Assemble output ───────────────────────────────────────────────────────────
echo -e "${BOLD}${MODEL}${RESET} [Pro]${BRANCH_STR} | in:${ITOK_FMT} out:${OTOK_FMT} | ctx ${PCT_COLOR}${PCT}%${RESET}${COMPACT_WARN} | ${MAGENTA}${COST_FMT}${RESET}${LINES_STR}${RESET_5H_STR}${RESET_7D_STR}"
