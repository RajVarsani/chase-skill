#!/usr/bin/env bash
# Usage: post_tags.sh <slack-message-link | channel_id[:thread_ts]> <user_id>...
# Posts "<@U1> <@U2>" only. Token env: SLACK_TOKEN_VAR (default SLACK_USER_TOKEN).
set -eu
dest="${1:?thread link or channel}"; shift
[ $# -gt 0 ] || { echo "no ids" >&2; exit 2; }
var="${SLACK_TOKEN_VAR:-SLACK_USER_TOKEN}"; tok="${!var:?set $var}"
ts=""
if [[ "$dest" =~ /archives/([A-Z0-9]+)/p([0-9]{10})([0-9]{6}) ]]; then
  ch="${BASH_REMATCH[1]}"; ts="${BASH_REMATCH[2]}.${BASH_REMATCH[3]}"
  [[ "$dest" =~ thread_ts=([0-9]+\.[0-9]+) ]] && ts="${BASH_REMATCH[1]}"
else
  ch="${dest%%:*}"; [[ "$dest" == *:* ]] && ts="${dest#*:}"
fi
text=""; for id in "$@"; do text+="<@$id> "; done; text="${text% }"
jq -n --arg c "$ch" --arg t "$text" --arg ts "$ts" \
  '{channel:$c,text:$t} + (if $ts=="" then {} else {thread_ts:$ts} end)' |
curl -sS https://slack.com/api/chat.postMessage -H "Authorization: Bearer $tok" \
  -H 'Content-Type: application/json; charset=utf-8' -d @- |
  jq -er 'if .ok then "posted" else error(.error) end'
