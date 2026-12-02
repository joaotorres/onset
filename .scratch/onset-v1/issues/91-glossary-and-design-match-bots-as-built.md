# 91: Glossary and design system match the bots as built

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the glossary defines the host, the add-bot control and the bot mark and says a bot casts no ready vote, and the design system drops a wrong line about a locked bot on the player scoreboard.

## Request

Deferred from 68. Behind the scenes: bring the glossary and one design system line in line with the bots as built. `GLOSSARY.md`'s Ready vote says "The vote every player casts", but a bot casts none and counts as ready from the moment it joins, and Play again counts active people only (SPEC, AI opponent > Adding a bot; §2 Edge cases). Host has no entry though Bot and SPEC §4 rest on it (the browser that created the room, holding its `host_game` cookie, not a player); the add-bot control and the bot mark, both terms SPEC sets in bold, have none either. `docs/design-system.md`, Components, `players/controller/_scoreboard` (v9) says of a locked entry "the bot mark and "you" take the same color", but the play scoreboard shows no "you" and the Bot mark component says the Locked tag is never on a bot: say what is built, or drop the clause.

## Spec references

No spec change: SPEC already says all of it, and the records are matched to it.

- SPEC.md, `## AI opponent` > `### Adding a bot` (the add-bot control, the bot mark, a bot ready at once, the room starting when every person has voted)
- SPEC.md, `## Shared: 2. Game Rules` > `### Edge cases` (a bot never votes and is never active, so Play again counts people only)
- SPEC.md, `## Shared: 4. Data Model` > `### Game` (`host_player_id`: the host is the browser holding `host_game`, not a player) and `## 8. Join page (/games/:code/players/join)` (hosting stays with the browser)

Edited by this triage, to match: GLOSSARY.md (Host, Add-bot control, Bot mark added; Ready vote rewritten) and docs/design-system.md v10, `## Components` > `### players/controller/_scoreboard` and `## Changelog`.

## Scope

Records only, edited in this triage: GLOSSARY.md and docs/design-system.md. No code, no tests.

- Glossary: **Host** (the browser that created the room, its `host_game` cookie, not a player; the player joining from it gets only the add-bot control on their screen), **Add-bot control** (three level buttons, one bot a tap, big screen and the host's player screen, "Room full" once every color is taken), **Bot mark** (after a bot's name wherever a name shows, read "bot"), and **Ready vote** saying a bot casts none, counts as voted to start, and Play again waits on active players only
- DESIGN `players/controller/_scoreboard`: the clause "the bot mark and "you" take the same color" dropped; one v10 changelog entry, no version bump, as tickets 53, 65 and 82
- Must not touch: any file under `app/`, SPEC.md, the canvas boards

## Acceptance criteria

- GLOSSARY.md has entries for Host, Add-bot control and Bot mark
- GLOSSARY.md's Ready vote no longer says every player casts it, and says a bot counts as voted to start and Play again waits on active players
- docs/design-system.md no longer says the bot mark and "you" take the locked entry's color, and its Changelog has the ticket 91 entry under v10

## Verification

`grep -c '^\*\*Host\*\*:' GLOSSARY.md && grep -c '^\*\*Add-bot control\*\*:' GLOSSARY.md && grep -c '^\*\*Bot mark\*\*:' GLOSSARY.md && grep -c 'A bot casts none' GLOSSARY.md && ! grep -q 'The vote every player casts' GLOSSARY.md && ! grep -q 'the bot mark and "you" take the same color' docs/design-system.md && grep -c 'ticket 91, the records corrected' docs/design-system.md`

Tests to write first: none, records only. Passed in this triage.

## Out of scope

- Adding the bot mark to the play scoreboard (ticket 69 builds it) or a "you" to it
- A glossary entry for the remove control (ticket 48, not built)
- Redrawing any canvas board, or a DESIGN version bump

## Comments

Decided: the ticket closes in triage as `done`, as tickets 58, 66 and 82 did, because every change is a records edit and a build session would spend itself on two files of prose. Instead of: a ready-for-agent brief.

Decided: the DESIGN clause is dropped rather than rewritten, because the play scoreboard renders no "you" (checked in `players/controller/_scoreboard`) and a bot never makes a wrong claim, so is never locked (SPEC, AI opponent > How a bot plays), leaving the clause nothing true to say. Instead of: a sentence on what color the mark would take on a locked entry.

Decided: Shared: Rules added in v8's "before the ✓, the Locked tag and the score" stays, because it is the mark's place in the order, which holds in every layout, and Components > Bot mark already says the Locked tag is never on a bot. Instead of: editing that rule too.

Decided: Host's Avoid list is "Owner, admin, host player", not "creator", because SPEC §8 Join page says "the creator" for the browser that made the room, and the player joining from it is no host. Instead of: avoiding "creator".

Decided: no glossary entry for the remove control, because it is not built (ticket 48) and the request named the add-bot control and the bot mark only. Instead of: adding it now.

Decided: Priority low, Feature "AI opponent", Model and Security empty, because no user notices a records fix and describing the host check changes no rule of who can do what. Instead of: Security yes for the Host entry.

Decided: no conflict with open tickets or the spec changes since the last deploy, because 88 and 89 edit SPEC §7 only, 90's `host?` is the same host check the Host entry describes, and 69 and 70 build what the new entries name. Instead of: blocking on any of them.
