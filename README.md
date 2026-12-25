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

### Reactor MCP only

`install.sh` adds Reactor MCP to Claude Code, Codex and VS Code, if they are on your computer. It uses the command of each client, edits no config file, and asks for no key. To see the commands first, add `--dry-run`.

```bash
git clone https://github.com/reactor-team/skills.git && ./skills/install.sh
```

### Skills only

```bash
npx skills add reactor-team/reactor-skills
```
