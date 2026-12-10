# 155: Glossary entry for remove control

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the glossary defines the remove control and says the host's own player screen shows it.

## Request

Deferred from 48. Behind the scenes: SPEC.md uses "remove control" as a defined term (SPEC AI opponent > Removing a bot, and the Fit and Keyboard focus bullets), but GLOSSARY.md has an Add-bot control entry (about line 59) and none for the Remove control. Add the entry, in the words of the Add-bot control's, and check SPEC.md for any other term it uses as defined that GLOSSARY.md lacks from tickets 48, 62 and 70. Records only.

## Spec references

No spec change: SPEC already says all of it, and the glossary is matched to it.

- SPEC.md, `## AI opponent` > `### Removing a bot` (Who and where, When, At once, no confirmation)
- SPEC.md, `## 8. Big screen (/games/:code)` (Waiting: a remove control on each bot's pill) and `## 8. Player screen (/games/:code/controller)` (1. Waiting: the host's own screen carries the add-bot control and a remove control on each bot's row)
- SPEC.md, `## Shared: 5. Routes` > Rate limits (The host's bot controls, ticket 62)

Edited by this triage, to match: GLOSSARY.md (Remove control added after Add-bot control; Host says the host's player screen shows the remove controls too).

## Scope

Records only, edited in this triage: GLOSSARY.md. No code, no tests.

- **Remove control**: the host's button on each bot, one tap removes it from a waiting room with no confirmation, on its big screen pill and its row in the host's own roster, never on a person, gone once play starts. Avoid: Kick, delete button, close button
- **Host**: the player joining from the host browser is recorded so their screen shows the add-bot control and the remove controls (SPEC §8 Player screen, 1. Waiting), still granting nothing else
- Must not touch: SPEC.md, docs/design-system.md, any file under `app/`

## Acceptance criteria

- GLOSSARY.md has a Remove control entry, after Add-bot control, in its shape (definition, then `_Avoid_`)
- GLOSSARY.md's Host entry names the remove controls beside the add-bot control on the host's player screen
- No other term SPEC.md sets as defined from tickets 48, 62 and 70 lacks an entry (Decided below)

## Verification

`grep -c '^\*\*Remove control\*\*:' GLOSSARY.md && grep -c 'shows the add-bot control and the remove controls' GLOSSARY.md`

Tests to write first: none, records only. Passed in this triage.

## Out of scope

- An entry for "The host's bot controls" (Decided below)
- Rewording SPEC.md or DESIGN's remove control text
- The other glossary edits open tickets ask for (139's Profile, 160's lockout seconds)

## Comments

Decided: the ticket closes in triage as `done`, as ticket 91 did for the other bot terms, because the change is two glossary edits and a build session would spend itself on one file of prose. Instead of: a ready-for-agent brief.

Decided: the Host entry also gains "and the remove controls", because since ticket 48 the host's own player screen shows them (SPEC §8 Player screen, 1. Waiting) and the entry said it showed the add-bot control only, the same gap the request names. Instead of: leaving Host as it was.

Decided: no glossary entry for "The host's bot controls", because it is a bucket label in SPEC §5 Rate limits, beside "The host's room actions" and "Room creation", naming the add-bot and remove controls together, both now defined. Instead of: a third entry.

Decided: no other term from tickets 48, 62 and 70 needs an entry, because the bold words SPEC added for them are the two controls and bullet labels (Who and where, When, What follows, Keyboard focus, Telemetry), and 70's host's own player screen is covered by the Host entry. Instead of: entries for those labels.

Decided: the Avoid list is "Kick, delete button, close button", because the control removes a bot rather than deleting a person or closing anything, and DESIGN draws it as an "×" that reads as a close button. Instead of: no Avoid line.

Decided: no conflict with open tickets or spec changes since the last deploy, because 139 and 160 edit other glossary entries (Account, Stats, Lockout) and 157 renames the host player check in code only. Instead of: blocking on any of them.

Decided: Priority low, Feature AI opponent (ticket 48's), Model and Security empty, because no user notices a records fix and describing the host's controls changes no rule of who can do what. Instead of: normal.

Deferred (minor): SPEC lines that lag the glossary and Claim profile: §4 `host_player_id` ("which player screen shows the bot control") and the Join page ("only so their player screen shows the add-bot control") name the add-bot control alone, where the Host entry and AI opponent say the host's player screen shows the add-bot control and the remove controls; and Delete account, After ("claims that browser's guest Player in a room ended within the last day") is narrower than Claim profile, which claims the guest Player in any room that still exists, a live room included. Make each say what the code and the other section say. Filed as 170.
