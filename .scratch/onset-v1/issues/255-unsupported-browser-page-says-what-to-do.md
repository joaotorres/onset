# 255: Unsupported-browser page says what to do instead

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Unsupported-browser page (406) says what to do instead of "Please upgrade your browser", which is a dead end on a smart TV: open Onset on a laptop and connect it to the TV, or play on phones without a big screen.

Seen by the owner on a Samsung TV (Samsung Internet 3 on Tizen). A TV's browser cannot be updated on its own, so the page's only advice leads nowhere.

The page also reaches people on an old phone or computer browser, for whom updating the browser is still the right advice.

Text only: the page keeps its look. `allow_browser` stays `:modern`. A big screen that works on old TVs is parked in `docs/future-direction.md` and is not part of this.

## Comments
