# OSC 7577 (Program Resume Protocol):
#   ESC ] 7577 ; pid=<pid>:time=<epoch>:argv=<b64,...>:mac=<sha256> ESC \
#
# Usage: osc7577-report <owner-pid> <argv...>
#
# The terminal checks that <owner-pid> is live on this PTY, its argv[0] matches
# <argv[0]>, and mac equals sha256(body ":" OSC7577_TOKEN).

[ -n "${OSC7577_TOKEN:-}" ] || exit 0
pid=${1:-}
shift || exit 0
[ -n "$pid" ] && [ "$#" -gt 0 ] || exit 0

# Base64-encode each arg so spaces, commas, and colons survive the wire format.
argv=""
for arg in "$@"; do
  b64=$(printf '%s' "$arg" | base64 -w0)
  argv="${argv:+${argv},}${b64}"
done

# Sign with the per-PTY token via stdin so the secret never appears in argv/ps.
body="pid=${pid}:time=$(date +%s):argv=${argv}"
mac=$(printf '%s:%s' "$body" "$OSC7577_TOKEN" | sha256sum | cut -c1-64)

# Write to /dev/tty: hook stdout is captured by the agent CLI, not the PTY.
printf '\033]7577;%s:mac=%s\033\134' "$body" "$mac" >/dev/tty 2>/dev/null || true
