---
name: reactor-models
description: Choose a Reactor model for a goal, and compare Reactor models on what they do, what they cost and where they run. Use when the user asks which Reactor model to use, what models Reactor has, what a model costs, or how two Reactor models differ. Reads the models and prices from Reactor at that time. Not for writing a prompt (use reactor-prompts) and not for deploying the user's own model (use reactor-deploy).
---

# Choose a Reactor model

Reactor adds and retires models often, and prices change. This skill gives the order of work and
the mistakes to avoid. Take every model name, input, limit and price from Reactor MCP or the
Reactor docs when you answer, never from memory.

## 1. Know the goal

Ask only for what changes the choice and the user did not say:

- **The result:** a finished clip, a live video to steer, a world to move through, an avatar that
  talks, a live edit of a camera, or actions for a robot.
- **The input:** text, an image, a video, audio, a camera, a microphone or a controller.
- **The use:** one result now, or an app that other people use.

## 2. List the models

- With Reactor MCP connected, `models_list` gives the models that the account can run. For a
  finished clip, `generation_models` gives the models that make clips.
- Without it, https://docs.reactor.inc/sitemap.xml lists every page, and each model has a folder
  below `https://docs.reactor.inc/model-api-reference/`. https://docs.reactor.inc/llms.txt has a
  short description of each model, but a model can be missing from it.
- For a robot policy, start at https://docs.reactor.inc/robotics/overview.md.
- Choose two to four models that fit the goal. Do not read every model.

## 3. Read each candidate

- With Reactor MCP, call `models_get` with the model. The result has its commands, its media
  tracks and its quick start. Without it, read `overview.md` and `schema.md` in the model's docs
  folder.
- If the top of the overview page says that the model is retired, remove it from the list.
- For a clip, call `generation_models` with `model` for the input fields and their limits, or read
  https://docs.reactor.inc/generations/model-inputs.md.
- For the price, call `pricing_get`. Without Reactor MCP, read https://api.reactor.inc/pricing,
  which gives the current price of each public model with no sign-in.
  https://docs.reactor.inc/resources/billing.md says how to read it and when billing starts and
  stops. The price is not on the model's docs page.
- Call `capacity_get` only when the user asks where a model can run or which GPU it needs.

## 4. Recommend

- Name one model first, with the reason in one or two sentences. The reason must come from the
  user's goal and from what you read.
- Then show the candidates in a short table: what each one does, what it takes, its price and one
  limit that matters for this goal.
- Give each price with its unit, and say that it is for the time that a session is active.
- Say what you could not read, such as a model with no price or no prompt guide.
- Give the link to the overview page of the model that you recommend.
- For the next step, use the skill for the task: `reactor-prompts` for prompts, `generate-clip` for
  a clip, `reactor-sdk` for an app and `reactor-robotics` for a robot policy.

## Mistakes to avoid

- Do not rank models on quality that you did not see. The docs do not compare quality. Say so,
  and offer a short test of two models. A test spends credits, so ask before you start one.
- A price is for session time, not for the length of the video. A clip of five seconds can cost
  more than five seconds of session time.
- A model in the docs can be closed to an account. With Reactor MCP, `models_list` is the answer
  for that account.
- Do not start a clip or a session to compare models unless the user asks.
