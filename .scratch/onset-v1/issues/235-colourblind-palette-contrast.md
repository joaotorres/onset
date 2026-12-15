# 235: Colour-blind card palette: blue and orange below 3:1 on the card face

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: The Color-blind card palette's blue and orange are a little darker, so card shapes stand out more against the card.

## Request

Colour-blind card palette: blue #648FFF and orange #FE6100 are 2.91:1 on the card face; darken them to reach 3:1 while keeping them distinct (.scratch/onset-v1/reviews/a11y-20261214.md §7)

From the accessibility audit a11y-20261214 (WCAG 1.4.11, Level AA). Marginal; the outline and striped shadings are thin strokes, where it matters most. The Classic palette passes. The new values must stay apart for deuteranopia and protanopia, the palette's reason for being.

## Spec references

- Shared: 10. Cards and visual system > Palette, the Color-blind bullet (settled at triage 235, commit 3d8a287): blue and orange darkened to at least 3:1 on the card face, the shades from the design pass, magenta kept. No further spec change
- DESIGN (`docs/design-system.md`, v26): Shared: Tokens (the Color-blind row); Shared: Rules added in v26 (the Color-blind blue and orange); Components > Settings menu (the Card colors chip); `cards/_card` (color mark); boards `cb-palette-sheet` and `cb-play-p8-light`

## Scope

- `app/assets/tailwind/application.css`: `--card-colorblind-0` `#648FFF` becomes `#4F7BF7`, `--card-colorblind-1` `#FE6100` becomes `#D96800`; `--card-colorblind-2` stays `#DC267F`. The comment above the block names DESIGN v26 beside v6. The cards (strokes, solid fills, stripes), the color marks and the settings menu's Card colors chip all read these variables, so nothing else in `app/` changes
- `spec/support/system/card_colors.rb`: the `colorblind` helper takes the new values, so every `spec/system/card_colors/*` example checks them
- `spec/requests/settings_sources_spec.rb`: the "writes each palette hex once" list takes the new values
- Must not touch: Classic, magenta, the card face, the color mark's form, the color words, `public/icon.svg`, `icon.png`, `favicon.ico`, the player color presets and the `#FE6100` used as an arbitrary non-preset color in `spec/models/player_spec.rb` and `spec/requests/players/create_spec.rb`

## Acceptance criteria

- Under Color-blind, every card color 0 shape stroke, solid fill, stripe and color mark computes to `#4F7BF7`, every card color 1 one to `#D96800`, color 2 still `#DC267F`, on the player screen, the big screen and the pages that render cards (the existing `spec/system/card_colors/*` examples, with the updated helper)
- The settings menu's Color-blind chip draws its marks in `#4F7BF7`, `#D96800` and `#DC267F`
- Under Classic nothing changes
- Each of the six palette hexes is written once under `app/`, in `application.css`, and neither `#648FFF` nor `#FE6100` appears under `app/`
- Each of the six card palette colors in `application.css` measures at least 3:1 against `--card-face` (WCAG relative luminance)

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Update the `colorblind` helper in `spec/support/system/card_colors.rb` and the hex list in `spec/requests/settings_sources_spec.rb` to the new values; both go red
- In `spec/requests/settings_sources_spec.rb`, under "the sources under app/", a new example that reads `--card-face` and each `--card-classic-*` and `--card-colorblind-*` value from `application.css`, computes the WCAG contrast ratio, and expects each at least 3.0; it fails on the old blue and orange (2.91)

## Out of scope

- The app icon (`public/icon.svg`, `icon.png`, `favicon.ico`), which draws IBM's old three colors on a tiny card
- Redrawing `CardColorsSheet` or the older `cb-*` boards: `cb-palette-sheet` and `cb-play-p8-light` win for the two values
- Renaming the colors or changing How to play and Not a Set wording
- Other findings of the same audit: 233 (podium rank) and 234 (dark selected segment) are their own tickets

## Comments

Design gap: SPEC §10 Palette fixes the Color-blind palette at the IBM values, **Blue** `#648FFF`, **Orange** `#FE6100`, **Magenta** `#DC267F`, and says "Its blue and orange measure 2.91:1 on the card face, just under the 3:1 bar for graphics; they stay as IBM sets them, because this is the palette players already know and the color mark tells the three apart by form, not by contrast." This request asks for the opposite, so the design pass cannot draw it until SPEC says which holds. Does SPEC change so the Color-blind blue and orange become darker shades from the design pass, each at least 3:1 on the `#FAFAFA` face (in the outline and striped shadings too) and still told apart from each other and from magenta under deuteranopia and protanopia, the hex values in §10 Palette and the "they stay as IBM sets them" sentence rewritten, or does the IBM palette stay as it is and this ticket close as `wontfix`? If it changes: is the palette still called the IBM palette, and do the color words ("blue, orange, magenta" in How to play and the Not a Set row) stay?

Decided: the user chose on 2026-12-14 to darken the Color-blind blue and orange to at least 3:1 on the `#FAFAFA` face, the outline and striped shadings included. They must stay apart from each other and from magenta under deuteranopia and protanopia, and the design pass picks the shades. SPEC 10 Palette now says this, and the old values and reason are kept as history. Instead of: keeping IBM's `#648FFF` and `#FE6100` at 2.91:1 and closing as wontfix.

Decided: SPEC describes the palette as IBM's colorblind-safe palette with blue and orange darkened, magenta keeps `#DC267F` (4.3:1), and the color words stay blue, orange and magenta everywhere (How to play captions, the Not a Set example, the GLOSSARY), so GLOSSARY does not change. Darker shades of the same hues are still blue and orange, and renaming them would only churn copy. Instead of: dropping the IBM name or renaming the colors.

Decided: gate 5 found no conflict. None of the undeployed SPEC changes (tickets 226 to 238) touch the card palette, and 229's card names use the same color words. Instead of: asking.

Decided: the design brief leaves `CardColorsSheet` and the `cb-*` boards as they are and asks for a new `cb-palette-sheet` and `cb-play-p8-light`, which win for the blue and orange values. Only two hex values change, and everything else on those boards is unchanged. Instead of: redrawing every `cb-*` board.

Decided: the design entry (DESIGN v26) changes the Color-blind tokens, blue `#648FFF` to `#4F7BF7` (3.65:1) and orange `#FE6100` to `#D96800` (3.39:1), magenta kept, for the cards, the color marks and the settings menu's Card colors chip, retires the v6 note that they stay as IBM sets them and marks the triage 41 Open question overturned, and replaces the quoted SPEC §10 Palette bullet with SPEC's current text (Shared: Tokens, Rules added in v26; Components > Settings menu), committed without asking, because this ticket's Request, the user's answer at triage 235 and the brief asked for 3:1 and the design pass chose these shades. Instead of: asking before changing the palette tokens.

Decided: no further spec change, because SPEC Shared: 10. Cards and visual system > Palette already asks for 3:1 and leaves the shades to the design pass, which DESIGN v26 now names. Instead of: writing the hex values into SPEC.

Decided: the scope is the two `--card-colorblind-*` variables in `application.css` plus the specs that pin them, because a search of the code for `#648FFF` and `#FE6100` finds them written once in `app/`, and the cards, the color marks and the settings chip all read those variables. Instead of: touching the card partial, the helper or the settings view.

Decided: the app icon (`public/icon.svg`, `icon.png`, `favicon.ico`) keeps IBM's old blue and orange, with no follow-up, because it is the app's logo rather than the Card colors setting, and WCAG 1.4.11 exempts logos. Instead of: recolouring the icon with this ticket or deferring it.

Decided: a spec that computes each card palette color's contrast against the card face and expects at least 3:1, because it keeps a later palette edit from slipping under the bar again. Instead of: pinning the hex values alone.

Decided: Priority normal, because the color mark still tells the three colors apart and the shortfall is marginal (2.91:1). Instead of: high.

Decided: Feature "Accessibility", shared with 229 to 234 and 236 to 238 from the same audit. Instead of: "Themes".
