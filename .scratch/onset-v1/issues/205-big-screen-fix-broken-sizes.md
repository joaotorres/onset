# 205: Fix the big screen where the bin/screens sheet shows it broken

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

Design gap: the sheet's broken rows are the four phone viewports (375×667, 390×844, 667×375, 844×390); at 1280×720, 1440×900 and 1920×1080 the same rows render as SPEC and the design system say. SPEC decides the big screen only from 1280×720 up: §8 Big screen opens "built for a TV at 2m, and must also fit a laptop down to 1280px wide", lays it out as "Two columns ... a 26rem right rail", keeps the band "always 9rem tall", and its Fit bullet covers "every window from 1280×720 up"; §8 Byline footer calls the big screen a full-screen view "with no page scroll". Nothing says what the big screen does on a phone or a tablet, so a brief would have the design tool invent the rules. Questions for triage:

**Which windows the big screen must work on.** Today the floor is 1280×720; the request asks for computer and phone, portrait and landscape.

**1.** Every window from 360px wide up, portrait and landscape, tablets (768×1024, 1024×768) included (recommended): matches the request and jt-playbook LAYOUT.md's phone band, and leaves no width between the phone and the laptop undefined.

**2.** Only the seven `bin/screens` viewports: the phones and the three laptops fit, windows between them (tablets, split laptop windows) stay undefined.

**3.** Keep the 1280×720 floor and show a short "Open this on a computer or TV" note below it: no phone layout to build, but the request's phone case stays unserved.

**Page scroll on a phone.** With 18 cards, 8 players and the band, something has to give on a 375×667 or 667×375 window.

**4.** No page scroll on any window, as now: everything shrinks to fit, as the player screen fits 18 cards and 8 players at 375×667 and 667×375 (recommended): a big screen is watched, not scrolled, and the band and the board stay in view together.

**5.** The page may scroll vertically below 1280×720: sizes stay closer to the laptop's, but on a phone the band or the scoreboard can sit off screen while a claim runs.

**What the big screen keeps on a phone.** The two-column layout and the 26rem rail cannot fit 375px wide.

**6.** Every part SPEC names stays (the room tile, the Players scoreboard, the board and deck line, the band, the waiting hero with QR, the pills, the bot controls, Start game, the ended podium, Play again and Back to the main screen); below 1280×720 and in portrait their arrangement comes from the design pass, as the player screen's three layouts do (recommended): nothing a TV shows goes missing on a phone, and the design tool owns how it stacks.

**7.** A phone big screen drops parts to make room (for example the room tile while playing and **Join from this computer →**), the dropped parts named in SPEC.

**What gives on a short window.** At 667×375 the 9rem (144px) band and the 80px of padding leave about 151px, under the QR's 160px floor, so the waiting hero cannot fit as SPEC reads today.

**8.** The band keeps a fixed height per window but steps down on short windows (for example under 500px tall), so the grid still never jumps within a window; the 160px QR floor holds (recommended): the QR is what a phone scans, the band only needs room for one line and its ring.

**9.** The band stays 9rem everywhere and the QR floor drops on short windows: phones may fail to scan a smaller code.

**10.** Both stay; the waiting state alone may scroll on short windows.
