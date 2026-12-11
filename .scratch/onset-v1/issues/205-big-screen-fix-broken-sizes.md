# 205: Fix the big screen where the bin/screens sheet shows it broken

Status: split
Kind: visual
Blocked by:
Priority: high
Feature: Page layout
Model:
Effort:
Changelog:
Split: yes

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

Gap settled by triage in SPEC §8 Big screen, Small windows (and its opening paragraph and Announcement band bullet). The ticket goes back to the design pass, now with rules to draw against.

Decided: the big screen works on every window down to 360px on its shorter side, portrait and landscape, tablets and split windows included, in a portrait and a landscape layout below 1280×720 (SPEC §8 Big screen, Small windows), because the request asks for a computer and a phone in both orientations and the phone band starts at 360, the standard (LAYOUT.md, How each class reflows). Instead of: only the seven bin/screens viewports, or a "open this on a computer" note under 1280×720.

Decided: no page scroll on any window, in any state, everything shrinking to fit, because SPEC already says so for the big screen (§8 Byline footer) and the player screen fits 18 cards and 8 players at 375×667 and 667×375. Instead of: a vertical page scroll below 1280×720.

Decided: every part the big screen shows stays on small windows, their place and sizes from the design pass, the 26rem rail, 14rem podium columns, 288px QR and 10rem room code being the wide layout's numbers and not floors, because dropping parts would change what the request asked for and the player screen's layouts set the precedent. Instead of: a phone big screen without the room tile or Join from this computer.

Decided: the announcement band keeps one fixed height per window and goes under 9rem only on windows under about 500px tall, the design pass naming the steps, while the 160px QR floor holds everywhere, because a phone must still scan the QR and the band needs only its lines and ring. Instead of: dropping the QR floor, or letting the waiting state scroll.

Decided: on small windows no line breaks inside a word and every name that does not fit truncates with an ellipsis, the band's headlines included, so each stays within two lines, because the rail's rows already do so and a hero line broken one letter per line is what the owner saw on a phone. Instead of: letting long names push a band headline to a third line.

Decided: the design brief leaves every built big screen board as drawn (`BigScreen`, `BigScreenTh`, `l-big-*`, `d-big-*`, `s-big-*`, `bot-big-*`, `claim-big-*`, `hide-big-*`, `deck-big-*`, `back-big-*`, `result-big-*`, `lvl-big-720-dark`), because they draw the wide layout from 1280×720 up, which tickets 67 to 198 built and this ticket does not change, so the code is the truth there and the small layouts are new boards beside them. Instead of: redrawing them from the code.

Decided: the brief draws six boards, the round's cap, across the broken states and both orientations: waiting 375×667 dark, waiting 667×375 light, claiming 390×844 dark, No Set 667×375 light, ended 375×667 light and the settings menu open while playing at 844×390 dark; the other states, 360×640, 640×360, the tablets and a split laptop window come back as fit arithmetic in the return. Instead of: a tablet board in place of one phone board, or a second round.

Design question: should the announcement band's box show on small windows while waiting and at the end of a game? It is empty in both states (`games/_announcement` renders nothing there), but SPEC §8 Big screen, Small windows names the band among the parts that stay in every state. With the box kept, waiting needs a page scroll at 375×667 portrait (111px over), on every landscape phone (88px over at 667×375), at 640×800 (48px over) and at 1280×600 (50px over), and the ended view is 44px over at 375×667 and 9px over at 667×375; 390×844, 768×1024 and 1024×768 fit either way. Option 1 (recommended, drawn on every `small-big-*` board, DESIGN v22): on small windows the box shows only while playing, and its height goes to the hero, the roster and the podium; SPEC Small windows would read "the announcement band while playing". Option 2: keep the box where it fits (portrait from 780px tall, landscape from 720px tall) and drop it below that; tall windows show an empty strip under the hero and the podium, as the wide layout does, and phones look as in option 1.

Decided: the big screen's board gap steps down on small windows, 8px on P1 and L1, 12px on P2, 16px on L2 and L3, and the claim border's `k` and `w` follow the gap (k1 w2, k2 w3, k2 w4), because SPEC Small windows gives the small-window sizes to the design pass and §10 Component's Big screen grid's 24px gap is read as the wide layout's number, as the 26rem rail is; DESIGN v22 changes the rules "the 9rem band", "the 24px gap" and "big screen `k` 3 `w` 6" to hold from 1280×720 up, and adds the settings button's small-window place, all within what this ticket's Request and brief asked for. Triage may add "from 1280×720 up" to SPEC §10 Component's Big screen grid line. Instead of: the 24px gap and k3 w6 on every window, which leave cards 39px wide at 375×667 against 51px and the border reaching past half the gap.

Decided: on small windows the announcement band's box shows only while playing; while waiting and once ended it renders nothing, so its empty box takes no room and its height goes to the hero, the pills and the podium, as every `small-big-*` board draws it (SPEC §8 Big screen, Small windows; DESIGN Open questions marked answered), because SPEC forbids page scroll and keeping the box overflows waiting at 375×667 (111px), on every landscape phone and at 1280×600, and ended at 375×667, while hiding an empty box takes nothing a user reads off the screen. Instead of: keeping the box where it fits (portrait from 780px tall, landscape from 720px tall), which leaves an empty strip on tablets and phones look the same.

Decided: SPEC §10 Component's Big screen grid line reads the 24px gap as the wide layout's, from 1280×720 up, with the smaller small-window gaps named by the design system, as the design entry proposed, because SPEC Small windows gives the small sizes to the design pass. Instead of: the 24px gap everywhere.

Decided: split into four tickets, published without a review of the breakdown, because portrait and landscape layouts in five steps for every big screen state, with the compact band panels and fit specs across ten windows, would not fit one fresh session; 206 builds the small-window shell and the playing state (layout steps, portrait and landscape arrangement, scoreboard, room tile, deck line, board gap and claim border, the band's heights and its empty box collapsed, the settings button and menu), and 207 (the band's compact panels), 208 (waiting) and 209 (ended) build on it, each fixing rows of the owner's sheet on its own. Instead of: one ticket, or a ticket per orientation.

Split into 206, 207, 208, 209.
