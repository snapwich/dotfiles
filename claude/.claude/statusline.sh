#!/usr/bin/env bash
# Claude Code statusline. Reads the statusline JSON on stdin.
# Shows the peer-messaging name (the name SendMessage/ListAgents use),
# which Claude Code keeps in ~/.claude/sessions/<pid>.json.

input=$(cat)
sid=$(jq -r '.session_id // empty' <<<"$input")

name=""
if [[ -n $sid ]]; then
  name=$(jq -rs --arg id "$sid" \
    'map(select(.sessionId == $id)) | max_by(.updatedAt // 0) | .name // empty' \
    ~/.claude/sessions/*.json 2>/dev/null)
fi

jq -r --arg name "$name" '
  (if $name != "" then "@" + $name + " · " else "" end)
  + "\(.model.display_name // "?")"
  + (if .effort.level then " " + .effort.level else "" end)
  + " · ctx \((.context_window.used_percentage // 0) | floor)%"
  + " · \(((.context_window.total_input_tokens // 0) + (.context_window.total_output_tokens // 0)) / 1000 | floor)k tokens"
' <<<"$input"
