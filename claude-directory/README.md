# Bonzai for Claude Code

Bonzai watches production, finds what broke and why, and opens the fix. Your agent keeps building.

```
/plugin marketplace add Developing-Gamer/bonzai-plugin
/plugin install bonzai@bonzai
```

Run `/mcp` and sign in to Bonzai with Google. The plugin holds no keys.

It adds:

- `/bonzai:setup` to set Bonzai up for a project, and `/bonzai:triage` to see what it found and why.
- The `bonzai` skill, which tells Claude when to call which Bonzai tool.
- Check-ins, once you say yes: Bonzai adds its check-in hook to the project's `.claude/settings.local.json`. Each message you send then asks Bonzai, with a key in `~/.bonzai-check-in-key`, whether a fix is newly waiting for you. It says one line at most every 3 hours and sends nothing from the chat.

If you added Bonzai before with `claude mcp add`, remove that entry (`claude mcp remove bonzai`) so its tools aren't listed twice.
