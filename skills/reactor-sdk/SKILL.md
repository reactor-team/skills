---
name: reactor-sdk
description: Build real-time video AI applications with Reactor SDKs. Use when code imports `@reactor-team/js-sdk` or `reactor_sdk`; when connecting a web/mobile frontend to a GPU-powered Reactor model; when streaming video via WebRTC with command-based control; when publishing webcam input for video-to-video transformations; when handling JWT authentication for Reactor; or when debugging Reactor connection lifecycle (disconnected → connecting → waiting → ready). SKIP when project uses unrelated WebRTC (e.g., plain video calling), or video pipelines that don't touch Reactor.
---

# Reactor SDK

Use the current documentation for every package name, method, argument, event, error field, and unit. This skill supplies integration order and pitfalls only.

## Read the matching guide

- A new app from the scaffold, with the token route wired up: https://docs.reactor.inc/quickstart
- Cross-language setup and the base client: https://docs.reactor.inc/sdk-reference/using-the-sdk
- Typed model clients: https://docs.reactor.inc/sdk-reference/typed-model-sdk
- React hooks and components: https://docs.reactor.inc/sdk-reference/react-hooks
- Python client: https://docs.reactor.inc/sdk-reference/python/reactor
- Python tracks and media handlers: https://docs.reactor.inc/sdk-reference/python/track
- JavaScript and Python error types: https://docs.reactor.inc/sdk-reference/types and https://docs.reactor.inc/sdk-reference/python/types
- Authentication and token refresh: https://docs.reactor.inc/authentication
- Current model roster: https://reactor.inc/models
- Model-specific commands and messages: https://docs.reactor.inc/model-api-reference/overview

Append `.md` to a documentation URL when a Markdown response is easier to consume. The documentation index, with the SDK pages for every language, is https://docs.reactor.inc/llms.txt.

For a frontend and backend in different languages, read both language guides and the authentication guide. Do not transliterate SDK calls or error handling between languages.

Reactor MCP, at https://mcp.reactor.inc/mcp, lets an agent list models and sessions and check usage and pricing on the person's account. Reactor Docs MCP, at https://docs.reactor.inc/mcp and installed as `reactor-docs`, searches these docs only and has no account access. Setup: https://docs.reactor.inc/resources/mcp-server.

## Integration order

1. Use the supplied deployment and its served schema, including for a custom model. When choosing a hosted model, consult the roster and read its schema. Pick a typed or base client from that contract.
2. Keep the API key on a trusted server. Give browser and distributed applications a server-issued, model-scoped session token; do not add a local-development exception for client-exposed environment variables.
   For a private app, authorize the viewer on both the page and the token route before issuing a token. Verify that signed-out and excluded viewers cannot open either, and that an allowed viewer can start a session.
3. Choose media elements and register lifecycle, message, track, and error handling before connecting.
4. Wait for the ready state before model commands or media publishing.
5. Render connection status from the SDK and model controls from the model's authoritative messages. Keep user drafts separate from active model state.
6. Exercise command refusal, a dropped connection, and token renewal independently. They need different UI and recovery behavior.
7. On teardown, disconnect the session, unpublish inputs, and stop every locally acquired media track. Cover component unmounts and partial setup failures too.

## Pitfalls

- Track names and message shapes belong to the model contract. Never infer them from another model or from an SDK helper name.
- Python media callbacks attach to tracks, not to the client as a whole. Keep them non-blocking and hand expensive processing to separate work.
- A Python asynchronous context manager owns cleanup; it does not replace the connection sequence shown in the current SDK guide.
- Token freshness and session authorization are related. Read the authentication guide before replacing a token mid-session so an existing session remains authorized.
- Recoverable transport handling does not imply durable model state. Rebuild application-owned state after a fresh session.
- JavaScript command calls can report refusal without rejecting, while Python uses exceptions. Read the error off the calling operation and do not mistake a model refusal for loss of connectivity.
- Error property names and retry units differ by SDK and have changed over time. Use the linked type references rather than remembered fields or hard-coded conversions.

## Verify the real lifecycle

Test connection, readiness, a successful command, a refused command, media teardown, and reconnection end to end. Test with no model tracks, one track, multiple tracks, a slow media handler, and a token close to expiry. Client-side mocks alone do not prove these cases.
