# 205: Fix the big screen where the bin/screens sheet shows it broken

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 204. Fix the big screen where the bin/screens sheet shows it broken.

The owner reviewed the contact sheet (`tmp/screens/index.html`) and listed these rows as broken:

- Big screen: waiting, no bots
- Big screen: waiting, with 2 bots
- Big screen: playing, idle
- Big screen: claiming (1 card picked)
- Big screen: No Set countdown
- Big screen: ended
- Settings menu open: on the big screen, playing

Seen on a real phone too: the big screen in portrait overlaps its panels and stacks "Scan or open onset.joaotorr.es" one letter per line. The app should work well on a computer and on a phone, portrait and landscape.

The owner flagged no player screen or content page rows, so the waiting roster on phone landscape from the earlier report is not part of this request. Rerun `bin/screens` to check the fix.

## Comments
