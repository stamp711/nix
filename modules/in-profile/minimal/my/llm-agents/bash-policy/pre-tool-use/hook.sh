# Shared PreToolUse hook body for Claude Code and Codex.
# Both pass the command in tool_input.command and expect the same JSON output.
command=$(jq -r '.tool_input.command // empty') || exit 0
[ -n "$command" ] || exit 0

# A command it could not judge stops nothing.
verdict=$(printf '%s' "$command" | bash-policy-check) && exit 0
[ -n "$verdict" ] || exit 0

printf '%s' "$verdict" | jq '{
  hookSpecificOutput: { hookEventName: "PreToolUse" } + (
    if .decision == "note"
    then { additionalContext: .reason }
    else { permissionDecision: .decision, permissionDecisionReason: .reason }
    end
  )
}'
