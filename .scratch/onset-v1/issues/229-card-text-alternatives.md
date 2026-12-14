# 229: Cards have no text alternative: name every card for screen readers

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Cards have no text alternative: board card buttons on the player screen have no accessible name, and big screen, landing and how-to-play card SVGs have no alternative; give each card a palette-aware name (e.g. "two red striped ovals"), also label or hide the hero and sheet QR codes and fix the roster ready ✓ label (.scratch/onset-v1/reviews/a11y-20261214.md §1)

From the accessibility audit a11y-20261214 (WCAG 1.1.1, 4.1.2, Level A). The audit's §1 lists every file and line, the suggested fix (sr-only text in the `cc-classic` / `cc-colorblind` spans so the name follows the viewer's palette without JS) and the constraint to keep the `board_card_N` ids for focus hand-back.

## Comments
