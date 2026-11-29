# Bonzai plugins

Bonzai watches production, finds what broke and why, and opens the fix. Your agent keeps building.

These packages add Bonzai to Claude Code, ChatGPT and Codex, and Cursor. Each one connects the
agent to `https://mcp.hibonzai.com/mcp`, where the person signs in with Google through Bonzai's
OAuth. No package holds a key.

```
.claude-plugin/marketplace.json    Claude Code marketplace (Codex desktop also reads it)
.agents/plugins/marketplace.json   ChatGPT and Codex marketplace
.cursor-plugin/marketplace.json    Cursor marketplace
claude-code/                       Claude Code plugin
claude-directory/                  claude-code/ for Anthropic's directory (built, no hook)
codex/                             ChatGPT and Codex plugin (Agent Plugins 1.0)
cursor/                            Cursor plugin
scripts/package-codex.sh           ZIP for OpenAI's plugin directory
scripts/build-claude-directory.sh  builds claude-directory/ from claude-code/
```

## What each plugin adds

|                        | Claude Code                         | ChatGPT and Codex                             | Cursor              |
| ---------------------- | ----------------------------------- | --------------------------------------------- | ------------------- |
| Bonzai's MCP server    | `.mcp.json`                         | `mcp.json`                                    | `mcp.json`          |
| `bonzai` skill         | yes                                 | yes                                           | yes                 |
| Set up, What needs me? | `/bonzai:setup`, `/bonzai:triage`   | `bonzai-setup` skill (runs after install)     | `/setup`, `/triage` |
| Check-in hook          | yes                                 | Codex from the marketplace, not the directory | no (see below)      |
| Always-on rule         | no (the server's instructions load) | no                                            | `rules/bonzai.mdc`  |

The `bonzai` skill says when to call which tool: get_status at the start and before each task,
record_intent before building a feature, report_problem for something broken outside the task,
check_test before retrying a failing test, report_to_bonzai when Bonzai itself falls short, and
the feedback tools (get_brief, list_themes, get_theme, search_feedback, list_insights,
trace_user). It adds to the server's own instructions rather than repeating them. The three
copies differ only in their Check-ins section.

**The check-in hook** is the one `set_up_check_in` hands out: on each message it reads `~/.bonzai-check-in-key` and asks `api.hibonzai.com/self-driving/check-in`
whether a fix is newly waiting. Without a key it stays quiet. The skill has the agent call
`set_up_check_in` with `plugin: true`, which returns only the key, since the plugin already runs
the hook. The copy in Anthropic's directory (`claude-directory/`) has no hook, since the
directory takes command hooks only from verified organizations: its skill calls
`set_up_check_in` the usual way, which adds the hook to the project's `.claude/settings.local.json`.
Cursor has no check-in: its `beforeSubmitPrompt` hook can only allow or block a prompt,
and `sessionStart` adds context only when a chat begins, where get_status already runs. OpenAI's
directory refuses packages with hooks, so `scripts/package-codex.sh` leaves `hooks/` out of the
ZIP; a Codex install from the marketplace keeps it.

## Install

**Claude Code**

```
/plugin marketplace add Developing-Gamer/bonzai-plugin
/plugin install bonzai@bonzai
```

Then `/mcp` and sign in. Anyone who added Bonzai with `claude mcp add` should remove that entry
(`claude mcp remove bonzai`), or the tools are listed twice.

**Codex (CLI and desktop)**

```
codex plugin marketplace add Developing-Gamer/bonzai-plugin
codex plugin add bonzai@bonzai
```

Codex signs in on first use (`codex mcp login bonzai` signs in now). To get the check-in, type
`/hooks` and trust Bonzai's.

**ChatGPT** — once listed, from the Plugins directory. Before that, the ChatGPT desktop app
installs it from the same marketplace: Plugins, then Bonzai.

**Cursor** — once listed, from the Cursor Marketplace (Customize). Before that, the MCP server
alone installs with this link:

```
https://cursor.com/install-mcp?name=bonzai&config=eyJ1cmwiOiJodHRwczovL21jcC5oaWJvbnphaS5jb20vbWNwIn0%3D
```

(`config` is base64 of `{"url":"https://mcp.hibonzai.com/mcp"}`; the app link is
`cursor://anysphere.cursor-deeplink/mcp/install?name=bonzai&config=…`, and the button image is
`https://cursor.com/deeplink/mcp-install-dark.svg`.)
