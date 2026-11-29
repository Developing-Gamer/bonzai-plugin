# Bonzai for Cursor

Bonzai watches production, finds what broke and why, and opens the fix. Your agent keeps building.

Install it from the Cursor Marketplace, or add only the MCP server:

[![Add to Cursor](https://cursor.com/deeplink/mcp-install-dark.svg)](https://cursor.com/install-mcp?name=bonzai&config=eyJ1cmwiOiJodHRwczovL21jcC5oaWJvbnphaS5jb20vbWNwIn0%3D)

Sign in to Bonzai with Google when Cursor asks. The plugin holds no keys.

It adds:

- `/setup` to set Bonzai up for a project, and `/triage` to see what it found and why.
- The `bonzai` skill, which tells the agent when to call which Bonzai tool.
- A rule that has the agent leave maintenance to Bonzai and check it before each task.

If you added Bonzai to `~/.cursor/mcp.json` before, remove that entry so its tools aren't listed twice.
