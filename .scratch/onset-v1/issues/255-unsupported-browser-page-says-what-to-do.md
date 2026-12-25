# 255: Unsupported-browser page says what to do instead

Status: wontfix
Kind: behavioural
Blocked by:
Priority: normal
Feature: App copy
Model:
Effort:
Changelog:

## Request

Unsupported-browser page (406) says what to do instead of "Please upgrade your browser", which is a dead end on a smart TV: open Onset on a laptop and connect it to the TV, or play on phones without a big screen.

Seen by the owner on a Samsung TV (Samsung Internet 3 on Tizen). A TV's browser cannot be updated on its own, so the page's only advice leads nowhere.

The page also reaches people on an old phone or computer browser, for whom updating the browser is still the right advice.

Text only: the page keeps its look. `allow_browser` stays `:modern`. A big screen that works on old TVs is parked in `docs/future-direction.md` and is not part of this.

## Spec references

- SPEC Shared: 10. Cards and visual system, Themes (the static error pages: the unsupported-browser page's message)

## Scope

One string, with the spec that pins it:

1. `public/406-unsupported-browser.html`: the message paragraph's inner HTML becomes exactly `<strong>Your browser is not supported.</strong><br> On a phone or computer, update your browser. On a TV, open Onset on a laptop and connect it to the TV, or play on your phones without a big screen.`
2. `spec/support/system/static_error_pages.rb`: the 406 entry's `message` takes the new text. The comment above `PAGES`, and the example "keeps the scaffold's title and message" in `spec/system/static_error_pages/markup_spec.rb`, say the messages are the scaffold's: reword both so they stay true with the 406 message being Onset's own

Must not touch: the page's title, header graphic, styles and script, the other four static error pages, `allow_browser versions: :modern`.

## Acceptance criteria

- The unsupported-browser page's message reads "Your browser is not supported. On a phone or computer, update your browser. On a TV, open Onset on a laptop and connect it to the TV, or play on your phones without a big screen.", its first sentence bold and followed by the existing line break
- The page no longer says "Please upgrade your browser"
- Its title is still "Your browser is not supported (406 Not Acceptable)", and its styles and script are unchanged
- The 400, 404, 422 and 500 pages are unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Write first: change the 406 `message` in the shared pages list and watch the markup spec's title and message example fail for that page, then change the page.

## Out of scope

- Telling a TV from a phone or computer, by user agent or script, to show each its own text
- A link, button or any new element on the page, or a larger text size on TVs
- An exception to `allow_browser` for TVs, or a simpler big screen for old TVs (`docs/future-direction.md`)
- Rewording the other static error pages
- `SPEC` and `DESIGN` edits: both already carry the change

## Comments

Decided: the message reads "Your browser is not supported. On a phone or computer, update your browser. On a TV, open Onset on a laptop and connect it to the TV, or play on your phones without a big screen.", because it gives both groups the request names their own next step. Instead of: "Please upgrade your browser to continue."

Decided: every browser gets the same text, because the page is a static file and one paragraph covers both cases. Instead of: detecting a TV and showing it only the TV advice.

Decided: SPEC §10 Themes quotes the new message and the design system's Static error pages entry points to it, with no design changelog entry, because both said the five pages keep the scaffold's messages and nothing about the look changes. Instead of: a design pass.

Decided: no other page carries the same dead end, because a search of the views, the static pages and the docs for browser-update advice finds only this one. Instead of: widening the scope.

On hold at the owner's request: ticket 257, Big screen for old TVs, carries the 406 message with new words. Do not build this one. If it is released, close it as `wontfix` once 257 is built.

Closed: ticket 264, the last part of 257, shipped the 406 message with its new words.
