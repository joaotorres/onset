# 235: Colour-blind card palette: blue and orange below 3:1 on the card face

Status: needs-triage
Kind: visual
Design gap: yes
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
