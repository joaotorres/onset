# 235: Colour-blind card palette: blue and orange below 3:1 on the card face

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Colour-blind card palette: blue #648FFF and orange #FE6100 are 2.91:1 on the card face; darken them to reach 3:1 while keeping them distinct (.scratch/onset-v1/reviews/a11y-20261214.md §7)

From the accessibility audit a11y-20261214 (WCAG 1.4.11, Level AA). Marginal; the outline and striped shadings are thin strokes, where it matters most. The Classic palette passes. The new values must stay apart for deuteranopia and protanopia, the palette's reason for being.

## Comments

Design gap: SPEC §10 Palette fixes the Color-blind palette at the IBM values, **Blue** `#648FFF`, **Orange** `#FE6100`, **Magenta** `#DC267F`, and says "Its blue and orange measure 2.91:1 on the card face, just under the 3:1 bar for graphics; they stay as IBM sets them, because this is the palette players already know and the color mark tells the three apart by form, not by contrast." This request asks for the opposite, so the design pass cannot draw it until SPEC says which holds. Does SPEC change so the Color-blind blue and orange become darker shades from the design pass, each at least 3:1 on the `#FAFAFA` face (in the outline and striped shadings too) and still told apart from each other and from magenta under deuteranopia and protanopia, the hex values in §10 Palette and the "they stay as IBM sets them" sentence rewritten, or does the IBM palette stay as it is and this ticket close as `wontfix`? If it changes: is the palette still called the IBM palette, and do the color words ("blue, orange, magenta" in How to play and the Not a Set row) stay?

Decided: the user chose on 2026-12-14 to darken the Color-blind blue and orange to at least 3:1 on the `#FAFAFA` face, the outline and striped shadings included. They must stay apart from each other and from magenta under deuteranopia and protanopia, and the design pass picks the shades. SPEC 10 Palette now says this, and the old values and reason are kept as history. Instead of: keeping IBM's `#648FFF` and `#FE6100` at 2.91:1 and closing as wontfix.

Decided: SPEC describes the palette as IBM's colorblind-safe palette with blue and orange darkened, magenta keeps `#DC267F` (4.3:1), and the color words stay blue, orange and magenta everywhere (How to play captions, the Not a Set example, the GLOSSARY), so GLOSSARY does not change. Darker shades of the same hues are still blue and orange, and renaming them would only churn copy. Instead of: dropping the IBM name or renaming the colors.

Decided: gate 5 found no conflict. None of the undeployed SPEC changes (tickets 226 to 238) touch the card palette, and 229's card names use the same color words. Instead of: asking.

Decided: the design brief leaves `CardColorsSheet` and the `cb-*` boards as they are and asks for a new `cb-palette-sheet` and `cb-play-p8-light`, which win for the blue and orange values. Only two hex values change, and everything else on those boards is unchanged. Instead of: redrawing every `cb-*` board.

Decided: the design entry (DESIGN v26) changes the Color-blind tokens, blue `#648FFF` to `#4F7BF7` (3.65:1) and orange `#FE6100` to `#D96800` (3.39:1), magenta kept, for the cards, the color marks and the settings menu's Card colors chip, retires the v6 note that they stay as IBM sets them and marks the triage 41 Open question overturned, and replaces the quoted SPEC §10 Palette bullet with SPEC's current text (Shared: Tokens, Rules added in v26; Components > Settings menu), committed without asking, because this ticket's Request, the user's answer at triage 235 and the brief asked for 3:1 and the design pass chose these shades. Instead of: asking before changing the palette tokens.
