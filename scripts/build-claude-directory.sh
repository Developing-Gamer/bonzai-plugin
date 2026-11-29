#!/bin/sh
# Builds claude-directory/, the copy of claude-code/ that Anthropic's plugin directory
# (claude.ai/directory/manage) tracks. The directory takes command hooks and manifest fields
# outside its allowed list only from Verified organizations, so this copy has no hooks/ and no
# "network" in plugin.json. Check-ins still work: without the plugin's hook, the skill has the
# agent call set_up_check_in the usual way, which adds the hook to the project's settings.
# The marketplace install (claude-code/) keeps its hook.
#
# Run from anywhere after any change to claude-code/; commit the result. --check only compares.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
src="$root/claude-code"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
out="$stage/claude-directory"
mkdir -p "$out/.claude-plugin" "$out/skills/bonzai"
cp -R "$src/.mcp.json" "$src/assets" "$src/commands" "$out/"
cp "$root/LICENSE" "$out/"

# plugin.json without "network" (and without the comma it leaves on the line before).
awk '
  # The comma goes only when "network" was the last field.
  /^  "network": / { drop = ($0 !~ /,$/); next }
  { if (NR > 1) { if (drop) { sub(/,$/, "", prev); drop = 0 } print prev } prev = $0 }
  END { if (drop) sub(/,$/, "", prev); print prev }
' "$src/.claude-plugin/plugin.json" > "$out/.claude-plugin/plugin.json"

# The hook sections (between the hook markers) describe the plugin's own hook.
replace_hook() {
  awk -v line="$3" '
    /^<!-- hook -->$/ { skip = 1; next }
    /^<!-- \/hook -->$/ { skip = 0; print line; next }
    !skip { print }
  ' "$1" > "$2"
}
replace_hook "$src/skills/bonzai/SKILL.md" "$out/skills/bonzai/SKILL.md" \
  'This version has no check-in hook of its own. When get_status has `check_in`, call set_up_check_in with client "claude" and do what it says, and keep any check-in hook this repository already has.'
replace_hook "$src/README.md" "$out/README.md" \
  '- Check-ins, once you say yes: Bonzai adds its check-in hook to the project'"'"'s `.claude/settings.local.json`. Each message you send then asks Bonzai, with a key in `~/.bonzai-check-in-key`, whether a fix is newly waiting for you. It says one line at most every 3 hours and sends nothing from the chat.'

fail() { echo "$1" >&2; exit 1; }
[ ! -e "$out/hooks" ] || fail "claude-directory has hooks; the directory refuses them"
! grep -q '"network"' "$out/.claude-plugin/plugin.json" || fail "plugin.json still has network"
! grep -q "plugin runs it now\|plugin true" "$out/skills/bonzai/SKILL.md" ||
  fail "The directory skill still describes the plugin's own hook"
grep -q '"name": "bonzai"' "$out/.claude-plugin/plugin.json" || fail "plugin.json lost its name"

if [ "${1:-}" = "--check" ]; then
  diff -r "$out" "$root/claude-directory" >/dev/null ||
    fail "claude-directory/ is out of date: run plugins/scripts/build-claude-directory.sh"
  echo "claude-directory/ is up to date"
  exit 0
fi
rm -rf "$root/claude-directory"
cp -R "$out" "$root/claude-directory"
echo "$root/claude-directory"
