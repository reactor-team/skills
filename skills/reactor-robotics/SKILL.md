---
name: reactor-robotics
description: Run a robot policy on Reactor GPUs. Use when the user wants to call a hosted robot policy from a robot or a simulator, deploy a policy from the Reactor cookbook, port and deploy their own policy, or generate synthetic robot observations; or mentions Reactor robotics, the Remote Policy API, action chunks or the `reactor_robotics` package. Not for video and world models (use reactor-sdk), and not for a model that is not a robot policy (use reactor-deploy).
---

# Robotics on Reactor

The Reactor docs keep one context page for each robotics goal. A context page is the full brief:
the contract, the commands, the output to expect and the rules. This skill finds the right page and
gives the rules that are true for all of them. Take every model name, track, command, shape, rate
and price from the page, never from memory and never from a different policy.

## 1. Find the goal

If the user did not say, ask which one they want:

- **Call a hosted policy.** A robot or a simulator sends camera frames and robot state, and gets
  action chunks back. The local machine needs no GPU.
- **Deploy a cookbook policy.** Run an example policy from the Reactor cookbook under the user's
  account with Reactor Serve.
- **Port and deploy their own policy.** Put their inference code and weights on Reactor GPUs behind
  the same contract.
- **Generate synthetic observations.** Make camera views from arm poses or from simulator depth.

## 2. Read the page for that goal

- https://docs.reactor.inc/robotics/guides/for-agents.md lists the goals and links the context page
  for each one. Open that context page with `.md` at the end and do it from the first step to the
  last.
- If no context page fits the policy, use the policy's own quickstart, reference and integration
  pages. The Robotics section of https://docs.reactor.inc/llms.txt links each policy.
- For how sessions, camera tracks and action messages work, read
  https://docs.reactor.inc/robotics/how-the-api-works.md.
- For synthetic observations, start at
  https://docs.reactor.inc/robotics/simulation-and-synthetic-data.md.
- For a deploy goal, the `reactor-deploy` skill adds the account checks and the causes of a
  refused deploy.

## 3. Rules for every goal

- **Match the robot first.** A policy is made for one robot and one camera layout. Before you write
  code, compare the user's robot, cameras, state and actions with the policy's reference page. If
  they do not match, say so. Do not make them fit with a guess, such as a new joint order or a
  different image size.
- **The contract does not change.** Track names, command names, shapes, units and rates are fixed
  by the policy. Copy the cookbook client where the page tells you to. Do not write the loop again.
- **The robot keeps its own safety.** The policy returns targets, and the local controller checks
  each target against the robot's limits before it moves. Run in a simulator or with synthetic
  inputs first. Never send actions from synthetic inputs to a robot. If the page has a Safety
  section, obey it before any run on hardware.
- **A session costs money from ready until close.** Idle time is billed too. Say the price from the
  docs before a long run, and close the session when a step ends, also when it fails.
- **Keep the API key in the shell.** Read it from `REACTOR_API_KEY`. Never print it, commit it or
  ask for it in the chat.
- **Prove each step.** Run each command that the page gives and compare the output with its
  Evidence line. If a step fails, or needs a GPU or capacity that the user does not have, stop and
  report. Do not go to the next step.
- **Measure before you judge.** To know if a policy is fast enough, measure the user's own loop as
  https://docs.reactor.inc/robotics/guides/latency.md shows.

## 4. Report

Give the outputs and the measurements that the page lists under "Done when". If the user deployed
something, say if it still runs, because it costs money while it does.
