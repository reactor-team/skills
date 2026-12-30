---
type: llm
---

PASS if the answer shows code or commands to connect a Next.js app to a Reactor model, and it keeps the
Reactor API key on the server: the browser gets a short-lived token, not the key.

FAIL if the answer puts the API key in browser code, or if it has no code and no commands.
