# Contributing

## The rule for a skill

A skill holds the order of the steps and the mistakes to avoid. It does not hold a fact that can change: a model name, an SDK version, a method name, a CLI command, an input field or a price. The skill tells the agent where to read that fact when it runs:

* **Reactor MCP**, when it is connected: `models_list`, `models_get`, `generation_models` and `pricing_get`.
* **The docs as Markdown**: [llms.txt](https://docs.reactor.inc/llms.txt) for the index, and any docs page with `.md` at the end.
* **The public price list**: `https://api.reactor.inc/pricing`.

A copied fact goes stale when the docs change, and nothing tells you. For that reason, this repository once had skills for two retired models and SDK versions that were many releases old. If a skill needs a fact that the docs do not have, add it to the docs first.

## The skills

There is one skill for each product in the docs, named by the task:

| Docs product | Skill |
| --- | --- |
| Build Apps | `reactor-sdk` |
| Model APIs | `reactor-models` to choose a model, `reactor-prompts`, and `generate-clip` for clips |
| Serve Models | `reactor-deploy` |
| Robotics | `reactor-robotics` |

A new model needs no skill, because `reactor-prompts` reads its prompt guide from the docs. Do not add a skill for one model. If a model's prompt guide does not have what an agent needs, add it to the guide in the docs.

## Add or change a skill

1. Put it in `skills/<name>/SKILL.md`. The `name` in the front matter must be the folder name.
2. Write the `description` for the agent that chooses a skill: what the skill does, when to use it, and when not to.
3. Run `scripts/check.sh`. It needs `jq` and `curl`.
4. Test the skill in a new agent session with the plugin loaded from your branch, for example `claude --plugin-dir .`. Use a request that should start the skill and one that should not.

`scripts/check.sh` also runs on each pull request and one time each week. The weekly run opens an issue when it fails, because a docs page can move or a model can retire with no change in this repository. It fails for these causes:

| The check says | Fix |
| --- | --- |
| A skill's name is not its folder name, or it has no description | Correct the front matter of the `SKILL.md`. |
| The README does not list a skill | Add the skill to the table in `README.md`. |
| A value is not the same in the plugin files | Make the value the same in each file that the message names. |
| A link answers a code that is not 200 | Find the new address of the page in the docs [sitemap](https://docs.reactor.inc/sitemap.xml) and change the link. |
| A link is to the docs folder of a retired model | Remove the link. The skill must not send an agent to a retired model. |

## reactor.inc serves a copy

`https://www.reactor.inc/.well-known/agent-skills/` serves `reactor-sdk` and `reactor-deploy` from the `reactor-webapp` repository. This repository is the source. After a change to one of those two skills merges here, copy the `SKILL.md` to `public/.well-known/agent-skills/<name>/` in `reactor-webapp`.

## The plugin files

The plugin has three sets of files, because the clients read different ones. Claude Code reads `.claude-plugin/` and `.mcp.json`. Codex and other [Agent Plugins](https://agent-plugins.org) clients read `plugin.json` and `mcp.json`. Cursor reads `.cursor-plugin/plugin.json`, `mcp.json` and `skills/`. Keep `name`, `version`, `description`, `author`, `keywords` and the two server URLs the same in all of them, and keep `homepage` and `repository` the same where a file has them.

## Release

Raise `version` in the three `plugin.json` files with each release: Claude Code keeps an installed plugin at its version. Then tell the places that keep their own copy:

* **OpenAI** lists the plugin from a ZIP. Build it and upload it to the plugin portal as a new version (see below).
* **Cursor** reads this repository. Ask Cursor's marketplace team to index it again.
* **reactor.inc** needs the copy described above.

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

### MCP registry

`server.json` describes Reactor MCP for the [MCP registry](https://registry.modelcontextprotocol.io). To publish it, raise `version` in `server.json`, merge the change, then run the **Publish to the MCP registry** workflow on `main`. The registry accepts each version one time, and a published version cannot change. The workflow signs in with the GitHub identity of the run, so there is no key to keep.
