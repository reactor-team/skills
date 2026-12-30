---
name: helios-prompts
description: Write prompt sequences for Helios, a real-time video frame generation model that creates video through multi-prompt continuation. Use when creating Helios prompts, video generation prompts, or when the user mentions Helios. Covers start prompts, follow-up prompts, sequence planning, and all Helios prompt rules (camera anchoring, lighting anchors, single-action follow-ups, progressive state tracking).
---

# Helios prompt writing

Use the [Helios prompt guide](https://docs.reactor.inc/model-api-reference/helios/prompt-guide) for prompt structure, wording rules, examples, token limits, and troubleshooting. Use the [schema](https://docs.reactor.inc/model-api-reference/helios/schema) for prompt scheduling, checkpoints, and rewind behavior.

Read the prompt guide before you write. Do not write a Helios prompt from memory: the guide has the rules, and they change with the model.

## Sequence-planning workflow

1. Choose one narrative arc before drafting: environmental interaction, object reveal or transformation, escalating intensity, or a character action sequence.
2. Outline a complete arc in four or five prompts: establish the scene, develop one change at a time, reach the payoff, and optionally settle the final state. Avoid stretching one idea beyond six prompts; add an intermediate beat only when it creates a meaningful visible transition.
3. Maintain a state ledger beside the outline. Record the subject, location, camera, lighting, style, important objects, and each object's changing condition after every prompt.
4. Draft the opening and follow-ups with the prompt guide. Carry the cumulative ledger forward so a later prompt cannot accidentally restore an extinguished candle, removed prop, earlier pose, or abandoned weather state.
5. Schedule the sequence with the schema's generation model, then review the rendered result as a sequence rather than grading each prompt in isolation.

## Arc shapes

- **Environmental interaction:** calm scene → environment activates → subject responds → peak effect → settled environment.
- **Object reveal or transformation:** concealed or initial state → visible transition → reveal → reaction → new stable state.
- **Escalating intensity:** baseline → first instance → multiplication or strengthening → peak → sustained effect or resolution.
- **Character action:** rest → preparation → main action → result or reaction → settling or celebration.

## Review pitfalls

- Check state transitions, not just prose consistency. Two prompts can use the same words while disagreeing about whether an action already happened.
- A changed object needs a visible cause or entrance. Do not let the ledger imply a teleporting prop merely because the next scene needs it.
- Judge later prompts against every previous change. Checking only the immediately preceding prompt loses long-running continuity.
- If the rendered take has already drifted, do not keep adding corrective prose to the same damaged history. Return to a good checkpoint and take a different direction as the prompt guide describes.
