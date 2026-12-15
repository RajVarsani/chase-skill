#!/usr/bin/env bash
# Usage: resolve_user.sh <email | display name>   (token env: SLACK_TOKEN_VAR, default SLACK_USER_TOKEN)
set -eu
q="${1:?email or name}"; var="${SLACK_TOKEN_VAR:-SLACK_USER_TOKEN}"; tok="${!var:?set $var}"
if [[ "$q" == *@* ]]; then
  curl -sS -G https://slack.com/api/users.lookupByEmail -H "Authorization: Bearer $tok" \
    --data-urlencode "email=$q" | jq -er 'if .ok then .user.id else error(.error) end'
else
  curl -sS -G https://slack.com/api/users.list -H "Authorization: Bearer $tok" --data-urlencode limit=1000 |
    jq -er --arg q "$q" 'if .ok then ([.members[] | select(.deleted|not) | select((.real_name//""|ascii_downcase)==($q|ascii_downcase) or (.profile.display_name//""|ascii_downcase)==($q|ascii_downcase)) | .id] | if length==1 then .[0] else error("matches: \(length)") end) else error(.error) end'
fi
