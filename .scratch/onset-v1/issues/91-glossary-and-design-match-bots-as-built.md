# 91: Glossary and design system match the bots as built

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 68. Behind the scenes: bring the glossary and one design system line in line with the bots as built. `GLOSSARY.md`'s Ready vote says "The vote every player casts", but a bot casts none and counts as ready from the moment it joins, and Play again counts active people only (SPEC, AI opponent > Adding a bot; §2 Edge cases). Host has no entry though Bot and SPEC §4 rest on it (the browser that created the room, holding its `host_game` cookie, not a player); the add-bot control and the bot mark, both terms SPEC sets in bold, have none either. `docs/design-system.md`, Components, `players/controller/_scoreboard` (v9) says of a locked entry "the bot mark and "you" take the same color", but the play scoreboard shows no "you" and the Bot mark component says the Locked tag is never on a bot: say what is built, or drop the clause.

## Comments
