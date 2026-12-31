---
name: reactor-prompts
description: Write prompts for any model on Reactor, for a video clip, a live video session, a world model or an avatar. Use when the user asks for a prompt, a prompt sequence, a scene, a persona or better results from a Reactor model, or names a model from docs.reactor.inc. Reads that model's own prompt guide from the Reactor docs before it writes.
---

# Prompts for Reactor models

Each Reactor model has its own prompt rules: the length, the structure, what a later prompt can
change, and which command or field takes the text. Those rules are in the model's prompt guide in
the Reactor docs. This skill gives the order of work and the mistakes to avoid. Take every fact
about a model from its guide and its schema, never from memory and never from a different model.

## 1. Find the model

- Use the model that the user named. If the user named none, ask what they want to make: a finished
  clip, a live video to steer, a world to move through, an avatar that talks, or a live edit of a
  camera. Then choose a model and say why in one sentence. When the user wants a comparison, or
  the choice is not clear, use the `reactor-models` skill.
- With Reactor MCP connected, its `models_list` tool gives the models that the account can run.
- Without it, find the model's folder in the docs. Each model has one at
  `https://docs.reactor.inc/model-api-reference/<folder>/`, and the folder is most often the model's
  name in lower case with hyphens. Open `overview.md` in that folder.
- If that page is not found, find the folder in https://docs.reactor.inc/sitemap.xml, which lists
  every page, or search with Reactor Docs MCP. https://docs.reactor.inc/llms.txt has
  a short description of each model to choose from. A model can be missing from it, so do not say
  that a model has no docs before you look in the sitemap.
- Read the top of the model's overview page. If it says that the model is retired, tell the user,
  give the replacement that the page names, and stop. Do not write prompts for a retired model.

## 2. Read its guide

- With Reactor MCP, call `models_get` with the model. The result has its commands, its quick start
  and, when the docs have one, its prompt guide. The result holds only the start of a long guide.
  For a public model, also read `prompt-guide.md` in the model's docs folder, which is the whole
  guide.
- Without it, read `prompt-guide.md` and `schema.md` in the model's docs folder.
- For a clip, also call `generation_models` with `model` for the input fields and their limits.
- If the model has no prompt guide, say so. Write from the schema, the overview and the tutorial,
  and keep the prompt a plain description.

Read the full guide. The rule that matters is often in a later section, such as the length limit
or the list of things the model cannot do.

## 3. Write

- Keep the user's subject, wording and intent. Add only what the guide asks for and the user left
  open, such as camera, light, motion or sound.
- Obey the guide's structure and limits exactly: the order of the parts, the length, and the words
  it tells you not to use.
- Use the guide's nearest example for the shape of the prompt, not for its content.
- When the model takes more than one prompt (a start and follow-ups, shots, scenes, key actions),
  plan the full sequence first, as the next section says.
- When the model takes other inputs (a reference image, a persona, a greeting, a voice), write or
  choose them as the guide says. They are part of the prompt.
- If the user gave a finished prompt and asked only to run it, do not rewrite it.

## A sequence of prompts

Plan the full sequence before you write the first prompt.

1. Choose one arc:
   - **The environment changes:** a calm scene, the environment starts to act, the subject
     responds, the peak, the settled scene.
   - **An object changes or is revealed:** the first state, a visible change, the reveal, a
     reaction, the new stable state.
   - **The intensity grows:** a baseline, the first instance, more or stronger, the peak, a held
     effect or an end.
   - **A character acts:** rest, preparation, the main action, the result, the settle.
2. Outline the arc in four or five prompts, unless the guide gives a different number: set the
   scene, make one change at a time, reach the payoff, and settle. Add a step only when it has a
   visible change of its own.
3. Keep a state list beside the outline: the subject, the place, the camera, the light, the style,
   the important objects, and the condition of each object after every prompt. Check each new
   prompt against the full list, not only against the prompt before it. A later prompt must not
   bring back a candle that went out or a prop that was removed.
4. Give each change a visible cause. An object does not appear only because the next prompt needs
   it.
5. If a rendered take has drifted, do not add corrective words to the same history. Go back to a
   good point, as the model's guide says, and take a different direction.

## 4. Give the result

- Give each prompt ready to paste, with the name of the command or field that takes it. Take that
  name from the schema.
- If the user is writing code, show the call from the model's quick start with the prompt in it.
  Do not invent a parameter, such as a seed, a negative prompt or a duration, that the schema does
  not have.
- Say which guide you used and give its link.
- To make a clip from the prompt, use the `generate-clip` skill. It spends credits, so do it only
  when the user asks. For a live model, the model's tutorial page shows a full app, and the
  `reactor-sdk` skill gives the client rules.

## Mistakes to avoid

- Rules do not move between models. A long cinematic paragraph that one model needs can break a
  model that wants one short instruction.
- A guide is not the answer. Apply it to the user's idea; do not send the guide back as a summary.
- When the result is bad, read the guide's section on problems before you add more words. More
  words on a prompt that broke a rule do not repair it.
- A model can refuse a prompt. Read https://docs.reactor.inc/resources/content-moderation.md
  before you change words to get past a refusal, and tell the user what was refused.
