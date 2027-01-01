# Reactor Skills

Skills and a plugin that teach a coding agent to work with [Reactor](https://www.reactor.inc): choose a model, generate video clips, write prompts for the models, build apps, deploy your own models, and run robot policies. The skills follow the [Agent Skills](https://agentskills.io/) format.

## What you can ask for

| Ask your agent | Skill |
| --- | --- |
| "Which Reactor model do I use for an avatar that talks, and what does it cost?" | [`reactor-models`](./skills/reactor-models) |
| "Make a 5-second clip of a red fox running through snow." | [`generate-clip`](./skills/generate-clip) |
| "Write the prompts for a live video of a storm that comes in over a harbor." | [`reactor-prompts`](./skills/reactor-prompts) |
| "Build a Next.js app that streams a Reactor video model and lets me type prompts." | [`reactor-sdk`](./skills/reactor-sdk) |
| "Deploy my model to Reactor and tell me why the build failed." | [`reactor-deploy`](./skills/reactor-deploy) |
| "Get a first action chunk from a hosted robot policy." | [`reactor-robotics`](./skills/reactor-robotics) |

`reactor-prompts` works for every model in the [Reactor docs](https://docs.reactor.inc/model-api-reference/overview), because it reads the prompt guide of the model you name.

The skills hold the order of the steps and the mistakes to avoid. They read model names, SDK versions, commands and prices from the docs when you use them, so a new model or SDK release needs no new skill.

## Install

### Plugin

In Claude Code and Codex, the plugin has all the skills and two MCP servers:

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

In ChatGPT, open the [Reactor plugin](https://chatgpt.com/plugins/plugin_asdk_app_6b346270f8648191abe2e9907b382d85) and click **Connect**. It has Reactor skills and Reactor MCP, but not Reactor Docs MCP. OpenAI reviews each version, so a change to the skills shows later in ChatGPT.

### Skills only

```bash
npx skills add reactor-team/skills
```

The skills work without the MCP servers. They then read the public docs, and `generate-clip` cannot run.

### Reactor MCP only

To add Reactor MCP without the skills, use the command for your client on [Reactor MCP](https://docs.reactor.inc/resources/mcp-server).

## Contribute

[CONTRIBUTING.md](./CONTRIBUTING.md) has the rule for what a skill can contain, how to add a skill, and how to release the plugin.

## License

The skills and the plugin files in this repository are under the [Apache License 2.0](./LICENSE).
