---
name: reactor-deploy
description: Deploy your own model on Reactor Serve, or port a research model to it from a paper, project page or inference code. Start here for porting advice, choosing a GPU path, or a combined port and demo request. Also use for reactor.yaml, reactor-runtime model authoring, CLI deployment, status, logs, usage or deployment errors (402/403/409/429), and to debug, scale, restart, update or roll back a live deployment. For a client of an already deployed model use reactor-sdk.
---

# Deploying a model on Reactor

This skill carries deployment order and failure triage. Use the current documentation for manifest fields, model signatures, CLI commands, flags, and output formats.

## Reference map

- Install, authenticate, scaffold, deploy, and connect a client: https://docs.reactor.inc/deploy/development/quickstart
- Manifest and configuration fields: https://docs.reactor.inc/deploy/platform/reactor-yaml
- Model class and generation lifecycle: https://docs.reactor.inc/deploy/development/reactor-app/model-anatomy
- Current CLI command index: https://docs.reactor.inc/deploy/cli-reference/commands
- Deployment behavior: https://docs.reactor.inc/deploy/platform/deploy
- Projects, environments, and staging: https://docs.reactor.inc/deploy/platform/projects
- Status and instance phases: https://docs.reactor.inc/deploy/platform/status
- Troubleshooting, and logs of one session: https://docs.reactor.inc/deploy/platform/troubleshooting
- Scaling: https://docs.reactor.inc/deploy/platform/scaling
- Restart and rollback: https://docs.reactor.inc/deploy/platform/revisions
- Porting existing inference code: https://docs.reactor.inc/deploy/development/port-your-model

Append `.md` to a documentation URL when a Markdown response is easier to consume. The documentation index is https://docs.reactor.inc/llms.txt.

## Reactor MCP

The CLI and Reactor MCP both read a deployment's state. Use the CLI for local code, builds and deploys. Use Reactor MCP for account data such as usage, capacity and prices, or when there is no terminal. The [production rules](#change-production-safely) apply to both.

Reactor MCP, at https://mcp.reactor.inc/mcp, lets an agent list projects, environments, revisions and instances, read logs, and check usage, GPU capacity and pricing on the person's account. A write tool can change the deployment on the first call: do not call one to see what it would do. Some writes return a plan and change nothing; the tool's own description says which. When a tool returns a plan, show it to the person, and confirm it only after they approve. The person signs in from the agent through the browser, or the agent sends an API key (`rk_...`) as a Bearer header. In Claude Code, run `claude mcp add --transport http reactor https://mcp.reactor.inc/mcp`, then `claude mcp login reactor`. Setup for other agents: https://docs.reactor.inc/resources/mcp-server. Reactor Docs MCP, at https://docs.reactor.inc/mcp and installed as `reactor-docs`, searches the docs only and has no account access.

## Deployment order

For existing inference code, [choose the porting path](#port-existing-inference-code) before checking account access. The steps below apply to hosted deployments.

1. Confirm that a person has enabled Serve access, remote builds, the deployed-model quota, and accelerator capacity for the account. Authentication alone does not grant these capabilities.
2. Follow the quickstart in order: install and authenticate before scaffolding, then edit the scaffold, deploy, and test a real session.
3. Treat the fresh scaffold as the current file layout. Use the manifest reference for configuration; do not recreate legacy split deployment files or require an optional configuration file.
4. Build on the ordinary model lifecycle in the model-anatomy guide. Implement the per-step generation contract rather than replacing it with a custom frame loop.
5. Put expensive initialization and warmup in the model's loading phase. Make warmup optional during local iteration so a short edit does not incur the full startup cost.
6. Treat output track names as public contracts. Rename one only with a client migration.
7. Validate the manifest, inspect the deployed environment, and open a session. A completed rollout alone does not prove that weights loaded or a client can receive output.
8. Test staging with a real session before promoting it. Preserve the tested image and weights together during promotion or rollback.

## Port existing inference code

If the person starts with a paper or project page, identify the released inference code and weights first. The port has its own skills. They are in the public reactor-runtime repository, https://github.com/reactor-team/reactor-runtime, next to the runtime that they describe. Do not write the port from this skill alone.

Those skills are written for video models. For a robot policy, `port-model` has its own path, `references/robot-policy.md`, which follows https://docs.reactor.inc/robotics/guides/agent/port-and-deploy; the `reactor-robotics` skill follows the same guide.

1. Clone reactor-runtime into a folder outside the person's project, and keep the whole `skills/` directory. Choose the path below and read its `SKILL.md` and linked references before starting its first phase.
2. `port-model` is the default. Reactor builds and runs the model. A GPU allocation on a Reactor account uses this path, even if the person names the GPU. Mentioning a spare node or detecting a local GPU also leaves this default in place.
3. Use `skills/port-model-with-gpu` only when the person has a GPU node that runs containers **and** asks to port or verify the model on that node. Read the [GPU skill](https://raw.githubusercontent.com/reactor-team/reactor-runtime/main/skills/port-model-with-gpu/SKILL.md) and [baseline and replay guide](https://raw.githubusercontent.com/reactor-team/reactor-runtime/main/skills/port-model-with-gpu/references/baseline-and-replay.md). Record a source baseline and replay the same conditions on the node. The port must reproduce the random draws with its own seeded generator. Never inject saved noise to make the outputs match. For a local demo use the node’s play page without a Serve deployment, API key or token route. Stop there unless the person requests hosting.
4. If the clone has no `skills/port-model` folder, read the `skills/` folder list and the porting guide in the reference map. Do not guess a skill name.
5. For an app on Serve, pass the running model identifier, served schema and working examples to `reactor-sdk`. If the person already has a deployed model and wants only a client, start there. For a private demo, restrict both the page and token route to the intended audience. Test allowed and denied access before sharing.
6. Come back to this skill when a deploy is refused. The triage below is about the account, not the port.

## Failure triage

A missing grant is an account-configuration task, not a reason to rewrite model code or retry in a loop. https://reactor.inc/agents/serve/access lists the exact response body and `quota_type` for each refusal.

- **Serve access denied:** a deployment write refused for disabled Serve access needs Reactor to enable that account. Email [team@reactor.inc](mailto:team@reactor.inc) with the account ID.
- **Bare forbidden on project creation:** on an account that already has Serve access, treat an unexplained permission refusal as an unset deployed-model quota and ask Reactor to set it.
- **Model quota exceeded:** remove an unused deployment or request a higher limit. Use the quota name returned by the failure in the request.
- **Session refused for depleted balance:** add funds at https://reactor.inc/account/billing before retrying session creation.
- **GPU allocation refused:** choose a region and accelerator covered by the account allocation, or request capacity from https://reactor.inc/serve/analytics.
- **Deployment exists but sessions cannot start:** check ready instances and accelerator availability, then try a session and read its failure. An allocation can exist while every suitable server is occupied.

Use the account-qualified name the scaffold and current credential establish. Do not turn organization-slug discovery into a manual support step.

## CLI habits

- Read `--help` on the installed CLI before you use a command or a flag. If it disagrees with the docs, follow `--help`. If a command is missing, the CLI can be old: ask the person to upgrade it.
- Use JSON output where the command has it, and do not parse tables. A dry run can still print its plan as text on stderr, so read both streams.
- Name the project and the environment in each command. Without a project, the CLI takes one from the shell or from the nearest `reactor.yaml`, and that can be the wrong one.
- Wait for the rollout before you say that a change worked. Deploy, update, scale, restart and rollback wait by default. A timeout stops the wait and not the change: wait again with `reactor status`, and do not send the change again.
- A wait for `ready` also ends when the environment is `stopped`. Check that instances run.

## Change production safely

**Ask the person before each write to production**, and to any other environment that serves real users, whatever its name: deploy, update, scale, restart, rollback, a changed variable or secret, a change to who can use the environment, or a delete of the environment or its project. The CLI does not ask for confirmation, so nothing else stops a mistake. A request such as "scale production to 5" starts these steps. It is not the approval.

1. For new code, weights or settings, make the change in staging first and test it with a real session.
2. Read the current state of production.
3. Do a dry run if the command has one. Deploy, `reactor environment update`, scale and rollback have one. Restart and delete do not, so say in your own words what they will do.
4. Show the person the project, the environment, the exact command, what changes, and what happens to [live sessions](#change-a-live-deployment). Then stop and wait for a clear yes.
5. Run only that command. If the plan changes, ask again. Then wait for the rollout and check the result.

If you cannot run the CLI, give the dry run and the read commands first. Give the write as a step for after the person agrees to the plan.

To pause an environment, scale it to zero. Do not delete the project for that: its name stays reserved.

## Debug a deployment

1. Read the status of the environment with `reactor status`.
2. If it is `degraded` or `failed`, or stays `deploying`, list its instances with `reactor environment instances`. Read the phase, the restarts and the reason of each one.
3. Read the logs of the failing instance by its ID. Set the start of the time range to before the failure, because the default range is short.
4. Find the cause before you change anything. A restart runs the same image, weights and settings, so it does not fix a bad one.
5. Fix the cause, deploy to staging, and test it as [Deployed is not serving](#deployed-is-not-serving) says. If production is down and an earlier revision worked, offer a rollback first.

For one bad session, find the instance that ran it with `reactor session runtime`, then read the logs of that instance. The logs of a session hold only part of the output: startup lines and plain `print` text are only in the logs of the instance.

## Change a live deployment

Choose the smallest change that does the job.

| Need | Action |
| --- | --- |
| More or fewer instances | Scale |
| The same version on fresh instances | Restart |
| An earlier version was better | Roll back to its revision |
| New weights or settings, same code | Update the environment, with no build |
| New code | Deploy |

- **Live sessions:** each of these changes can cut off people who use the model now. An instance that is replaced or removed ends its open session; it does not wait for the person to finish. A rolling change does this one instance at a time, and `--immediate` ends every live session of the environment at once. A scale-down does not choose idle instances first. Say this before you ask for the yes. On GPUs, a replacement starts after the old instance stops, so an environment with one instance cannot start sessions in between.
- **Rollback:** read `reactor environment history` and choose the last revision that worked. It is not always the previous number, because a scale or a changed setting also makes a revision. Rollback restores only the image and the weights. It keeps the current variables, secrets, GPU, instance count and regions, so it does not undo a bad setting.

## Deployed is not serving

A model loading large weights and a model stuck in a crash loop can look identical from a deployment summary. Read instance state and logs with the CLI or Reactor MCP, then make a client connection. Verify media output and one model command before calling the deployment healthy.
