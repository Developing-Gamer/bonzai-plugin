#!/bin/sh
# Builds the ZIP for OpenAI's plugin directory (platform.openai.com/plugins) from codex/.
# The directory refuses packages with lifecycle hooks, so hooks/ stays out; the marketplace
# install keeps it. Run from anywhere; writes dist/bonzai-codex-<version>.zip next to codex/.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sed -n 's/^  "version": "\([^"]*\)".*/\1/p' "$root/codex/plugin.json")
[ -n "$version" ] || { echo "No version in codex/plugin.json" >&2; exit 1; }
out="$root/dist/bonzai-codex-$version.zip"
mkdir -p "$root/dist"
rm -f "$out"
# The skill's hook section (between the hook markers) is for the marketplace install only. The
# directory version has no hook, so it keeps any check-in hook set up earlier and follows
# get_status, never removing a working hook for one the plugin doesn't bring.
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cd "$root/codex"
cp -R plugin.json mcp.json README.md assets skills "$stage/"
awk '
  /^<!-- hook -->$/ { skip = 1; next }
  /^<!-- \/hook -->$/ {
    skip = 0
    print "This version has no check-in hook. When get_status has `check_in`, follow it as it asks, and keep any check-in hook this repository already has."
    next
  }
  !skip { print }
' skills/bonzai/SKILL.md > "$stage/skills/bonzai/SKILL.md"
if grep -q "plugin runs it now" "$stage/skills/bonzai/SKILL.md"; then
  echo "The directory skill still tells agents to remove the old hook" >&2
  exit 1
fi
cd "$stage"
zip -q -X "$out" plugin.json mcp.json README.md assets/logo.png \
  skills/bonzai/SKILL.md skills/bonzai-setup/SKILL.md
cd "$root"
zip -q -X "$out" LICENSE
if unzip -l "$out" | grep -q "hooks/"; then
  echo "The ZIP has hooks; the directory refuses it" >&2
  exit 1
fi
echo "$out"
