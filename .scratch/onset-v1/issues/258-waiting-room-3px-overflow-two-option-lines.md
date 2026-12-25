# 258: Waiting room overflows by 3px with two option lines

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 256. On the big screen's waiting room at about 1280×820, with Deck levels and Hide scores on, 8 long names and 3 bots, the content runs 3px past the play area at the top and bottom, because the scan line wraps with the real address onset.joaotorr.es

## Comments

Decided: behavioural, because SPEC §8 Big screen, Fit already asks for everything to stay inside the play area at every height from 1280×720 up, and 256 settled the same wrap with three option lines by an existing size. Instead of: a design pass.
