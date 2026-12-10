# 164: Design system's settings cookie lines match SPEC

Status: done
Kind: behavioural
Blocked by:
Priority: low
Feature: Themes
Model:
Effort:
Changelog: Behind the scenes: the design system's notes on the settings menu and the display cookies say again what SPEC says since ticket 116, the yearly renewal and the background request after a pick included.

## Request

Deferred from 116. Behind the scenes: `docs/design-system.md` says in about line 396 that the settings controller only "writes the cookies", and about line 193 lacks the year-renewal and background-request sentences that SPEC.md carries (about lines 430 and 500, tickets 78 and 116). Bring both lines level with SPEC and search the design system for any other sentence about the settings controller or the display cookies that predates 116, with a changelog entry. Records only.

## Spec references

No spec change: SPEC `## 10. Cards and visual system` (`### Palette`, `### Themes`) and `## 8` Settings menu (The year) already say it. Edited by this triage, to match them, in `docs/design-system.md`:

- `## Shared: Visual rules` > `### SPEC §10. Cards and visual system` > `#### Palette`: the Stored per browser bullet, and the selected card sentence
- `#### Component`: the Big screen grid bullet
- `#### Themes`: the Every page bullet and the pointer to what SPEC §10 Themes also holds
- `## Components` > `### Stimulus controllers`: the `settings` controller
- `## Changelog`: a v17 entry for ticket 164

## Scope

Records only, edited in this triage: `docs/design-system.md`. No code, no tests, no SPEC edit.

- Palette, Stored per browser: SPEC's sentence on the `card_colors` cookie's fresh year on every page load and the pick's background request, verbatim
- The `settings` controller: a pick writes both cookies and changes the page, then sends both picks in one `POST /display_preferences`, one request at a time, rewriting both cookies on failure; every page load takes the picks from the cookies
- Themes pointer: names the `theme` cookie's renewal and the background request
- The same flaw elsewhere in the quote: the selected card sentence, the Big screen grid bullet and Themes' every page bullet, verbatim from SPEC
- Must not touch: SPEC.md, GLOSSARY.md, any file under `app/`, the design system's version number

## Acceptance criteria

- The quoted SPEC §10 Palette, Component, Visual system and Themes in the design system read as SPEC §10 does, apart from the design system's own notes (the Triage 09 line and the Themes pointer)
- The `settings` Stimulus controller line names the background request and the page-load sync
- No other sentence in the design system about the settings controller or the display cookies predates 116 (Decided below)
- A changelog entry names ticket 164

## Verification

`grep -c 'a pick sends it in the same background request' docs/design-system.md && grep -c 'POST /display_preferences. so the server sends each cookie' docs/design-system.md && grep -c 'ticket 164, the records corrected to SPEC' docs/design-system.md`

Tests to write first: none, records only. Passed in this triage.

## Out of scope

- The design system's Settings menu and Settings button components: they say how the menu looks, and SPEC §8 holds how picking works
- Any other part of the design system that lags SPEC outside the §10 quote

## Comments

Decided: the ticket closes in triage as `done`, as 122, 155 and 160 did for records fixes, because the change is a handful of sentences in one file and a build session would spend itself on prose. Instead of: a ready-for-agent brief.

Decided: the request's "about line 193" and "about line 396" are the Palette's Stored per browser bullet (now line 296) and the Stimulus controllers' `settings` entry (now line 667), because the file has grown since 116's review and those are the two places that name the cookies and the controller. Instead of: looking for other lines by number.

Decided: the selected card sentence, the Big screen grid bullet and Themes' every page bullet are brought level with SPEC too, because they are the same flaw, the design system's SPEC §10 quote lagging SPEC (loop-rules 11, a fix covers the whole flaw), and the stale grid bullet gave the pre-107 size rule. Instead of: only the cookie lines.

Decided: the Settings menu component gets no cookie sentence, because it records the menu's look and the design system leaves how picking works to SPEC §8; the only other cookie mentions, Palette's Picking bullet and the Themes pointer, are current once the pointer names the renewal. Instead of: copying SPEC §8's The year into the component.

Decided: the changelog entry stays under v17 with no version bump, as records corrections 82, 91, 97, 125 and 126 did. Instead of: v18.

Decided: no conflict with open tickets or spec changes since deploy-20261209-1805, because none of the open tickets touches the design system's §10 quote or its Stimulus controllers, and no SPEC change since then touches the display cookies. Instead of: a blocker.

Decided: Priority low, Feature Themes (116's), Model and Security empty, because no user notices a records fix and the cookies hold no identity. Instead of: normal, or Security: yes.
