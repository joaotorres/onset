# 219: Instant visual feedback on tap, before the server answers

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Make the app feel more responsive: a tap or click gives visual feedback locally at once, before the request reaches the server.

Proposed in conversation, for triage to settle:

- Pressed state on every tappable control (CSS `active:`), not only the few that have it today
- A shared pending state while a form submits: Turbo already sets `aria-busy` on the form and disables the submitter, unused today; style it once (dimmed button, small spinner, `data-turbo-submits-with` label where useful), shown only after about 100 ms so fast answers do not flicker
- Optimistic updates only where the outcome is certain: "I'm ready" and the bot level cycle, maybe add bot; the server's broadcast confirms or reverts. Set claims stay server-decided (who was first is the server's call)

## Comments
