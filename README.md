# Reactor Skills

Skills follow the [Agent Skills](https://agentskills.io/) format.

## About

* [`skills/helios-prompts`](./skills/helios-prompts) - Craft effective prompts for Helios video generation
* [`skills/sana-streaming-prompts`](./skills/sana-streaming-prompts) - Turn rough edit intent into production-grade SANA-Streaming video-editing instructions
* [`skills/lingbot-world`](./skills/lingbot-world) - Author interactive LingBot video worlds, from quick prose prompts to full JSON virtual worlds
* [`skills/lingbot-world-2-prompts`](./skills/lingbot-world-2-prompts) - Turn a scene idea into LingBot-World 2 session prompts (base prompt + action slots + seed image)
* [`skills/reactor-sdk`](./skills/reactor-sdk) - Build real-time video AI apps with the Reactor JS and Python SDKs
* [`skills/generate-clip`](./skills/generate-clip) - Generate a finished video clip through Reactor MCP
* More coming soon as we approach public beta

## Install

### Plugin

The plugin has all the skills and two MCP servers:

* **Reactor MCP** (`https://mcp.reactor.inc/mcp`) works with your Reactor account: clips, deployments, logs and usage. You sign in to Reactor in your browser. With read and write access, it can change your account and spend credits.
* **Reactor Docs MCP** (`https://docs.reactor.inc/mcp`) searches the public documentation. It needs no sign-in.

In Claude Code:

```
/plugin install reactor --marketplace reactor-team/skills
```

In Codex:

```bash
codex plugin marketplace add reactor-team/skills
codex plugin add reactor@reactor
```

The plugin has three sets of files, because the clients read different ones. Claude Code reads `.claude-plugin/` and `.mcp.json`. Codex and other [Agent Plugins](https://agent-plugins.org) clients read `plugin.json` and `mcp.json`. Cursor reads `.cursor-plugin/plugin.json`, `mcp.json` and `skills/`. Keep `name`, `version`, `description`, `author`, `keywords` and the two server URLs the same in all of them, keep `homepage` and `repository` the same where a file has them, and raise `version` in the three `plugin.json` files with each release: Claude Code keeps an installed plugin at its version.

### ChatGPT plugin package

OpenAI lists a plugin from a ZIP that you upload to its plugin portal. To build the ZIP, you need `jq` and `zip`:

```bash
scripts/build-openai-zip.sh
```

The script writes `dist/reactor-openai-<version>.zip` with `plugin.json`, `skills/`, `assets/` and `openai/mcp.json` as `mcp.json`. It stops when a listing field is over OpenAI's limit or when the review cases are not five positive and three negative.

* The listing text, the icons, the review cases and the release notes are in `plugin.json` under `extensions["com.openai"]`.
* `openai/mcp.json` has only Reactor MCP, with its sign-in settings. OpenAI connects one MCP server for each plugin. The sign-in settings are in this file and not in `mcp.json`, because the Agent Plugins schema does not permit them on a server.
* Each tool name in a review case must be a tool that Reactor MCP has. When a tool changes, change the cases.
* Do not put a test account, a password or reviewer instructions in the package. You enter those in the portal. The script stops when `plugin.json` has a `test_credentials` or `reviewer_instructions` field, and `scripts/test-build-openai-zip.sh` checks that it does.

### ChatGPT plugin package

OpenAI lists a plugin from a ZIP that you upload to its plugin portal. To build the ZIP, you need `jq` and `zip`:

```bash
scripts/build-openai-zip.sh
```

The script writes `dist/reactor-openai-<version>.zip` with `plugin.json`, `skills/`, `assets/` and `openai/mcp.json` as `mcp.json`. It stops when a listing field is over OpenAI's limit or when the review cases are not five positive and three negative.

* The listing text, the icons, the review cases and the release notes are in `plugin.json` under `extensions["com.openai"]`.
* `openai/mcp.json` has only Reactor MCP, with its sign-in settings. OpenAI connects one MCP server for each plugin. The sign-in settings are in this file and not in `mcp.json`, because the Agent Plugins schema does not permit them on a server.
* Each tool name in a review case must be a tool that Reactor MCP has. When a tool changes, change the cases.
* Do not put a test account, a password or reviewer instructions in the package. You enter those in the portal. The script stops when `plugin.json` has a `test_credentials` or `reviewer_instructions` field, and `scripts/test-build-openai-zip.sh` checks that it does.

### Reactor MCP only

To add Reactor MCP without the skills, use the command for your client on [Reactor MCP](https://docs.reactor.inc/resources/mcp-server).

### Skills only

```bash
npx skills add reactor-team/skills
```
