#!/usr/bin/bash
# Enable advanced.share_ipc for one Portable app by creating a user-level config.
# The user config fully replaces the system one, so rerun this after the app
# package changes /usr/lib/portable/info/<appID>/config.toml.
set -euo pipefail

app="${1:-com.tencent.wechat}"
src="/usr/lib/portable/info/${app}/config.toml"
dst="${XDG_CONFIG_HOME:-$HOME/.config}/portable/info/${app}/config.toml"

[[ -f "$src" ]] || { echo "No system config: $src" >&2; exit 1; }
mkdir -p "$(dirname "$dst")"

awk '
	/^[[:space:]]*(share_ipc|shareIPC)[[:space:]]*=/ { next }
	{ print }
	/^\[advanced\][[:space:]]*$/ { print "share_ipc = true"; done = 1 }
	END { if (!done) print "\n[advanced]\nshare_ipc = true" }
' "$src" > "$dst"

echo "Wrote $dst"
diff "$src" "$dst" || true
