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
3. Run `scripts/check.sh`. It needs `jq` and `curl`. `scripts/test-check.sh` tests its comparison of the plugin files.
4. Run the test suite, as the next section says. If the skill is new, add a case for it.

`scripts/check.sh` also runs on each pull request and one time each week. The weekly run opens an issue when it fails, because a docs page can move or a model can retire with no change in this repository. It fails for these causes:

| The check says | Fix |
| --- | --- |
| A skill's name is not its folder name, or it has no description | Correct the front matter of the `SKILL.md`. |
| The README does not list a skill | Add the skill to the table in `README.md`. |
| A value is not the same in the plugin files | Make the value the same in each file that the message names. |
| A link answers a code that is not 200 | Find the new address of the page in the docs [sitemap](https://docs.reactor.inc/sitemap.xml) and change the link. |
| A link is to the docs folder of a retired model | Remove the link. The skill must not send an agent to a retired model. |

## Test the skills

`evals/` has one case for each thing a skill must do: write a prompt for a model, write a prompt sequence, refuse a retired model, choose a model, call a robot policy, build an app, deploy a model, debug a failed deployment, ask before it scales production, roll back, port a model, and say that Reactor is not connected when a clip is asked for. Porting cases distinguish a Serve allocation, an unused GPU node, a requested local replay with a play page and a client for an existing deployment. One case makes sure that no skill starts for a question that is not about Reactor. Each case is one `case.yaml` with the request and its checks: the skill that must start, the docs page that the agent must read, and what the answer must and must not say.

Run the suite with Claude Code 2.1.269 or later:

```bash
claude plugin eval . --allow-tools "WebFetch(domain:docs.reactor.inc)" "WebFetch(domain:api.reactor.inc)" "WebFetch(domain:raw.githubusercontent.com)" --no-publish
```

* Each case starts a new agent session, so the run spends Claude usage. It does not run in CI. For a quick look, add `--runs 1 --ablation none`, and `--case <name>` for one case.
* The run starts no MCP server. The agent reads the public docs, the public runtime guides and the public price list, and no clip or session can start.
* The report is in `evals/results/`, which git ignores. `--no-publish` keeps it on your machine.
* Three cases name a model. If the docs retire `pika-h3-flex` or `helios`, or remove the page of `sana-streaming`, change the case to a different model.

## reactor.inc serves a copy

`https://www.reactor.inc/.well-known/agent-skills/` serves `reactor-sdk` and `reactor-deploy` from the `reactor-webapp` repository. This repository is the source. The weekly check fetches both published files and flags differences from main. If the site is behind, run `pnpm skills:sync <full commit on main>` in the website repo. After a release, refresh both copies in `reactor-webapp` from the same released commit. Check that each file under `public/.well-known/agent-skills/<name>/` matches the source byte for byte.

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
