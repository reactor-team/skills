---
name: generate-clip
description: Generate a finished video clip with a Reactor model through Reactor MCP. Use when the user asks to make, generate or render a video or clip from a prompt, image, video or audio with Reactor. Not for building an app or for a live session.
---

# Generate a clip

Use the tools of Reactor MCP. If they are missing or ask for sign-in, tell the user to connect
Reactor and choose **Read and write**. Never ask for an API key in chat.

1. **Pick a model.** Use the one the user named. Otherwise call `generation_models` and choose from
   the list. Say which model you chose and why, in one sentence. If the user asks which model is
   best or what each one costs, use the `reactor-models` skill.
2. **Read its inputs.** Call `generation_models` with `model`. Take field names and limits from that
   result, never from memory.
3. **Write the prompt.** Use the `reactor-prompts` skill: it reads the prompt guide of that model.
   Keep the user's subject, wording and intent. Add camera, light, motion and sound only where the
   user left them open.
4. **Add files, if any.** Call `files_create`. For a local file, upload it to the `upload_url` that
   comes back, then use the `file_id`. For a file on the web, pass its `https` URL. That works only
   when URL inputs are on for the account.
5. **Start it.** Call `generations_create`. The clips start at once, so say the model's hourly price
   from `generation_models` as you start. The price is for each hour that the model runs, not for
   each hour of video. If `generation_models` gives no price, tell the user before you start, and ask
   if they still want to spend credits. If the user asked for more than one clip, put them in one
   call, up to the number that `generations_create` permits.
6. **Get the result.** Call `generations_get` with `wait_seconds` until the clip is done, and give
   the user the link. Say how long the link works and how long the files are kept, as the tool
   says. Skip this step only if the user says that the clip plays in the chat: you cannot see a
   card.

## Rules

- A clip spends credits. Start only the clips that the user asked for.
- If a clip's status is `unknown`, do not send it again. It may be running.
- If a clip fails, give the reason. Suggest a change, and ask before you try again.
