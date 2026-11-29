# Bonzai for ChatGPT and Codex

Bonzai watches production, finds what broke and why, and opens the fix. Your agent keeps building.

The plugin connects to Bonzai at `https://mcp.hibonzai.com/mcp`. You sign in with Google when you install it; the package holds no keys. It adds two skills: `bonzai`, which tells the agent when to call which Bonzai tool, and `bonzai-setup`, which sets Bonzai up for a project.

Installed by hand in Codex, it also runs Bonzai's check-in hook (`hooks/hooks.json`): each message you send asks Bonzai, with a key in `~/.bonzai-check-in-key`, whether a fix is newly waiting for you. Codex runs it once you trust it in `/hooks`. The directory version leaves the hook out.

Try:

- "What does Bonzai need from me right now?"
- "Why did Bonzai open its latest fix, and how sure is it?"
- "What are users complaining about most this month?"
