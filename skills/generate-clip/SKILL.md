---
name: generate-clip
description: Generate a finished video clip with a Reactor model through Reactor MCP. Use when the user asks to make, generate or render a video or clip from a prompt, image, video or audio with Reactor. Not for building an app or for a live session.
---

# Generate a clip

Use the tools of the `reactor` MCP server. If they are missing or ask for sign-in, tell the user to
connect Reactor and choose **Read and write**. Never ask for an API key in chat.

1. **Pick a model.** Use the one the user named. Otherwise call `generation_models` and choose from
   the list. Say which model you chose and why, in one sentence.
2. **Read its inputs.** Call `generation_models` with `model`. Take field names and limits from that
   result, never from memory.
3. **Write the prompt.** Keep the user's subject, wording and intent. Add camera, light, motion and
   sound only where the user left them open. If a prompt skill for that model is installed, use it.
4. **Add files, if any.** Call `files_create`. For a local file, upload it to the `upload_url` that
   comes back, then use the `file_id`.
5. **Start it.** Call `generations_create`. The first call returns a plan with the price. Show the
   plan and wait for the user to agree to it. Then send the same call with `confirm` and the
   `approval_token`. Put up to three variations in one call, so the user approves once.
6. **Get the result.** If the chat shows a card with the clip, stop: it updates by itself. Otherwise
   call `generations_get` with `wait_seconds` until the clip is done, and give the user the link. Say
   that it works for a few minutes and that files are kept for 48 hours.

## Rules

- A clip spends credits. Never start one that the user did not agree to.
- If a clip's status is `unknown`, do not send it again. It may be running.
- If a clip fails, give the reason. Suggest a change, and ask before you try again.
