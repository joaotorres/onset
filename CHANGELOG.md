# Changelog

What each deploy shipped, newest first, from the tickets' Changelog: lines.

## 2026-12-26, deploy-20261226-2119

- The host can change the game options while the room waits, with the new Game options button on their own screen. (267)
- You can create a room on the TV itself with one press of the remote, and the first person to join picks the game options on their phone. (268)
- A phone or computer that loses its connection for a moment, or is still connecting when the game starts, now catches up by itself, so you no longer get stuck on the waiting screen once the game is on. (269)
- The big screen and the TV screen have a link out of the room at any point, and the players' game carries on. (271)

## 2026-12-25, deploy-20261225-1615

- With every game option on, the big screen's line telling players where to join is slightly smaller in laptop-sized windows, so the text no longer runs past the QR code. (256)
- With any game options on, the big screen's waiting room now fits laptop windows and phones held sideways. (258)
- Open onset.joaotorr.es/tv in a TV's own browser, old smart TVs included, and enter a room's code to see its scoreboard. (260)
- The TV screen shows the QR code, the room code and who is ready while a room waits, and updates by itself. (261)
- The TV screen shows the cards while you play, marks the picked, found and wrong ones, outlines new ones and says how much of the deck is left. (262)
- The TV screen announces each call, found Set, wrong claim, No Set and forfeit under the board, with the countdown running. (263)
- The TV screen shows the winner and the podium when a game ends, and an old smart TV that opens Onset goes straight to the TV screen. (264)

## 2026-12-20, deploy-20261220-1242

- Behind the scenes: system specs wait for the browser window to reach its set size before measuring. (254)

## 2026-12-19, deploy-20261219-0402

- How to play's end-of-game rule now says First to 5 instead of quick game, and the join page's color hint says each faded color's letter shows who has it. (253)
- Behind the scenes: a sign-in test no longer fails now and then on a random digest. (248)
- Behind the scenes: game analytics now record a First to 5 game whose deck runs out as ended by the deck, not as a quick win, whatever the scores. (249)
- Behind the scenes: tests pin that a forfeited player's frozen score counts in the Win by 2 lead. (250)

## 2026-12-15, deploy-20261215-1747

- A found Set's panel, the arrival outline and the locked-out shake no longer restart when the screen refreshes, so they fade out on time. (191)
- Screen readers now name every card ("two red striped ovals", in the card colors you picked), and read the QR codes and ready marks sensibly. (229)
- Screen readers read every page with English pronunciation, whatever the device's language. (230)
- The home page, join page, player screen and big screen each have their own browser tab title and a main heading for screen readers. (231)
- Screen readers now read out who is calling SET!, No Set calls, found Sets and wrong claims as they happen, and confirm when the invite link is copied. (232)
- The rank on each podium bar sits on a dark chip, so it reads clearly on every player colour in both themes. (233)
- In the dark theme, the selected option in the game mode, bot, theme and card colours choosers is lighter, so it stands out from the others. (234)
- The Color-blind card palette's blue and orange are a little darker, so card shapes stand out more against the card. (235)
- The locked-out Wrong! and Time's up! panel no longer shakes when your device asks for reduced motion. (236)
- On the join page, colour swatches show a focus outline for keyboard users, and screen readers hear the colour error or hint with the group. (237)
- Screen readers now hear when the game starts and ends, who won, and how many players are in the waiting room. (238)
- Screen readers hear "Ready, waiting for n more" on game over once you tap Play again, and each further vote. (239)
- Tapping a card during a No Set countdown now calls SET! as the SET! button does, and a card tap that fails for lack of connection no longer blocks the next one. (240)
- A First to 5 game can now need a 2-point lead to win, with a Win by 2 points option on the landing page. (242)
- A found Set now shows for 3 seconds instead of 5 before the next cards arrive. (243)
- New cards that appear after a Set are outlined in cyan, no longer the green of the claimed Set. (244)
- The other players see "Alex forfeited" for 5 seconds on the big screen and on their own screens, read out by screen readers. (245)
- You can forfeit a game from your player screen: you stop playing, your score is kept, and the game ends if only one player is left. (246)
- A player who forfeits shows greyed with a Forfeited tag on every scoreboard and the final standings, keeping their place by score. (247)
- Behind the scenes: bin/test-all and bin/screens stop with the failing step's output when the test database or CSS build fails. (183)
- Behind the scenes: a login is renewed only when a page is opened, and a login link's token stays out of the server log even when its address has doubled slashes. (226)
- Behind the scenes: tests for room ends with a deleted account, the found Set's deal, No Set deals and bot level changes, and stale comments and names dropped. (227)
- Behind the scenes: the spec, the glossary and the design system say what the app does again, nothing changes for players. (228)

## 2026-12-14, deploy-20261214-0046

- The waiting room on your phone lists players one under another, numbered, and scrolls the list when there are too many to fit. (212)
- On a computer window 720px tall or more, the waiting screen shows the QR code above the room code, with no Show QR button to tap. (213)
- On the player screen the room code and the settings button now sit together at the top right instead of in a footer, and the settings menu opens below the button. (214)
- On the big screen the settings button now sits at the top right, as on every other screen, with the room code beside it during a game and the add-a-bot tile under it while waiting. (215)
- In a room with hidden scores, the waiting screen shows the hidden-scores eye once, beside the line that explains it, not again next to your name. (216)
- In the waiting list on your player screen, bots no longer show a pointless ready check, and the host's bot level control now looks like a button with a cycle arrow. (217)
- The host's add-a-bot buttons on the waiting screen are smaller, each sized to its level's word instead of a third of the row. (218)
- Buttons and other controls change color the moment you press them, on every screen, instead of shrinking. (220)
- A button you tap shows a spinner in place of its label when the answer takes more than a moment. (221)
- Holding a card you can tap on your board draws a gray ring around it, and after tapping a card for SET! the ring pulses until your claim opens. (222)
- Behind the scenes: a test now checks that all 8 host roster rows fit without scrolling at 1280x800. (223)

## 2026-12-12, deploy-20261212-1515

- The big screen now fits phones and tablets while playing, in portrait and landscape, with no page scroll. (206)
- On phones and tablets the big screen's announcement band now fits every call and result inside it, a long name cut short with an ellipsis. (207)
- The big screen's waiting room fits phones and tablets: the QR code, room code, players, bot controls, Start game and Add a bot all show without scrolling, and no word breaks across lines. (208)
- On a phone or a tablet the big screen's game over view fits: the winner's headline, the podium, Play again and Back to the main screen, with no scrolling. (209)
- Behind the scenes: bin/screens photographs every screen in every state at phone and desktop sizes into one contact sheet. (204)

## 2026-12-11, deploy-20261211-0039

- Logged in with a saved name and a preferred color, opening a room's link joins you straight in, and the settings menu has a Name and colors link to change them. (193)
- When you're logged in, Start a game comes set the way you last started one: Standard or First to 5, Hide scores and Show the deck as levels. (195)
- When you're logged in, Start a game's A bot choice comes set the way you last picked it. (196)
- You can start a game with a bot already in the room, at Easy, Medium or Hard, from the landing's new A bot choice. (197)
- The host can change a waiting bot's level with one tap on the level control on its pill or roster row. (198)
- On the host's own player screen, a bot's level shows as a small three-bar meter, so names like "Easy bot" now fit beside it. (199)

## 2026-12-10, deploy-20261210-1338

- A claim's picks now wear a yellow border on every screen, and turn red for 5 seconds after a wrong claim or a time's up; the Wrong and Time's up panels no longer show cards, and Time's up says how many cards were picked. (186)
- After a correct Set the point counts at once and the three cards stay on the board, bordered green, for 5 seconds while nobody can call SET! or No Set; then they go and the board is dealt back up to 12. (187)
- The found-set banner no longer covers the board: a green "found a Set" panel shows above SET! instead, and the big screen's "found a Set" panel no longer shows the cards. (188)
- After a Set is found, the new cards land in that Set's own spots, so the rest of the board stays put. (189)

## 2026-12-10, deploy-20261210-1007

- You can delete your account and its stats from your stats page, after a confirm page, and the main screen then says it is done. (129)
- The settings menu's Theme and Card colors options now size to their labels, so "Match device" has room on each side. (143)
- Your stats page has a Back link to the main screen and the same width as the other screens. (144)
- Logging in without a name now asks for one and up to 3 preferred colors, and joining a room then fills in your name and the first of your colors still free; change them from your stats page. (145)
- Screen readers now announce the join page's colors as "Color 1" to "Color 8", and a taken one as "Color 3, taken by Alex". (147)
- A game now always ends, even if a player joined it or logged in just as their account was being deleted. (148)
- Log in, or Your stats and Log out once you are logged in, now sit at the top of the landing, join, How to play, stats, name and colors and delete account pages, beside the settings button. (165)
- Behind the scenes: the remove control's fit, look and focus move have specs. (153)
- Behind the scenes: the host's room set-up in the system specs has one home. (154)
- Behind the scenes: the glossary defines the remove control and says the host's own player screen shows it. (155)
- Behind the scenes: the rate limit, join page, game result and redraw spec helpers each live in one shared place. (156)
- Behind the scenes: one method decides which player screen shows the bot controls. (157)
- Behind the scenes: the add-bot buttons on the big screen and the host's player screen come from one shared partial. (158)
- Behind the scenes: the specs read the one shared presets helper instead of five copies of it. (159)
- Behind the scenes: SPEC's implementation plan notes that a wrong Set's lockout is 3 s when it cost a point since ticket 106, and says what the code has in place of `Game#ended?`'s end check. (160)
- Behind the scenes: the big screen fit specs read the height steps from the stylesheet and check the join link and QR rules in one place. (161)
- Behind the scenes: a bot's timer is raised in one place, which the game and the bot's own move both use. (162)
- Behind the scenes: the login and display cookie specs read Set-Cookie attributes and expiry from one shared helper. (163)
- Behind the scenes: the design system's notes on the display cookies, the settings menu, the selected card, the big screen grid and the themed pages match SPEC again. (164)
- Behind the scenes: the system specs' guest join flow lives in one helper. (166)
- Behind the scenes: the inside-the-play-area and no-page-overflow spec checks each live in one script. (167)
- Behind the scenes: the remove-bot specs now fail when the remove control or the disabled-button focus guard is broken. (168)

## 2026-12-09, deploy-20261209-1805

- You can log in to Onset with a code sent to your email, from the main screen, and log out again. (130)
- Your own browser keeps logging in even when strangers type wrong codes for your email. Each IP address is limited to 10 codes sent and 30 code tries in 10 minutes. (131)
- The login email has a link too: open it and press Log in to log in on that browser. (132)
- On the join page you can log in to count the game in your stats or continue as your player from a second browser, and logging in keeps the player you already joined with. (133)
- Logged in, you can see your games played, sets found, win rate and fastest claim on your stats page. (134)
- The login code screen now tells you that you can also tap the link in the email. (135)
- A room's join page no longer shows "This room is full" or other messages that only stop a new join above Continue as NAME, which still works. (138)
- Behind the scenes: your login link's secret no longer appears in the server's logs. (137)

## 2026-12-04, deploy-20261204-1632

- Once a game ends, a "Back to the main screen" link takes you to the main screen from the big screen and from every player's phone, under Play again (under the "Ready" line once a player has voted). Long names on the winners' podium are cut with an ellipsis, and the big screen's ended spacing is a little tighter on wide windows. (123)
- On a short phone screen, the standings keep all 8 rows visible longer: the gap above Play again shrinks to nothing before the list starts to scroll. (126)
- Behind the scenes: the spec's list of the Game actions now says which ones take the lock and return nil when ignored, and which three do neither. (124)
- Behind the scenes: the spec and the design system now say the ended big screen's gaps as built, 40px above the podium and 44px above Play again on a 1920x1080 window. (125)
- Behind the scenes: the game over and link look specs share one copy of their helpers, and the hover-rule check reads only the link's own classes. (127)

## 2026-12-03, deploy-20261203-2026

- A new "Hide scores until the end" option when starting a game keeps every score off the screens until the game ends. (109)
- A new "Show the deck as levels" option shows the deck as beginning, middle or end instead of the number of cards left. (110)
- Behind the scenes: the two stale-broadcast system specs share one page_version helper. (121)
- Behind the scenes: the spec's lists of the Game and Player methods now name every public method the code has, and no longer name three that never existed. (122)

## 2026-12-03, deploy-20261203-1119

- The host can remove a bot from a waiting room with an x on its pill or row, and the keyboard focus moves on to the next bot. (48)
- The host can add or remove a bot at most 30 times a minute, apart from the Start game limit. (62)
- The host can add an Easy, Medium or Hard bot from their own phone's waiting screen, with no big screen needed. (70)
- Everyone else now sees the cards a player picks while calling SET!, as they tap, ringed in that player's color. (104)
- When a player calls SET!, the big screen's announcement and the other players' screens show the call in that player's color. (105)
- Bots of different levels now share the Sets by pace, instead of the fastest bot taking every one. (115)
- A theme or Color-blind pick now lasts a year wherever you made it, even on a screen that never reloads. (116)
- Behind the scenes: the room's free colors and the host check each have one home. (90)
- Behind the scenes: the no-page-scroll check in the system specs now lives in one shared helper. (117)
- Behind the scenes: the join page's color re-render after a clash now picks from the room's free colors only. (118)
- Behind the scenes: the two request specs that read Set-Cookie headers share one helper module. (119)
- Behind the scenes: the year-long display cookie check in system specs lives in one shared helper. (120)

## 2026-12-02, deploy-20261202-2000

- The big screen join link now fits under its QR code on devices whose font is up to 15% wider than a Mac's. (103)
- A wrong Set or a Time's up now locks you out for 3 seconds instead of 15 when it cost you a point. (106)
- Cards on the big screen shrink to fit beside the scoreboard instead of covering it when the window is narrow. (107)
- The game now ends as soon as the deck runs out, and the End game vote is gone. (108)
- The locked-out panel shows "−1" only when you actually lost a point. (111)
- The join link under the QR code keeps its 20px line on screens under 768px tall, so the QR column is no taller than before. (112)
- Behind the scenes: the design system's lockout notes now match the 3 s and 15 s rule. (113)
- Behind the scenes: a locked-out player's screen looks up the failed claim once per render instead of twice. (114)

## 2026-12-02, deploy-20261202-1119

- Bots now play: each calls SET! on a Set after its level's delay, and the bot mark shows beside its name during play and at game over. (69)
- On laptops under 800px tall, such as 1366×768 and 1280×720, the big screen's Players list shrinks so all 8 players fit above the settings button. (71)
- On the big screen, a full room of long names now fits on laptop screens 720px tall and up, with smaller player pills on short screens and a name too long for its pill ending in "…". (73)
- With a keyboard, the button you pressed keeps its focus when the screen updates, so adding three bots takes three presses of Enter. (88)
- A bot no longer calls SET! sooner than its level's delay after the game starts or restarts, the board changes or a claim ends. (96)
- Behind the scenes: the big screen's height steps are named by the height they start under. (83)
- Behind the scenes: bots no longer get player screen updates nobody receives. (89)
- Behind the scenes: the glossary defines the host, the add-bot control and the bot mark and says a bot casts no ready vote, and the design system drops a wrong line about a locked bot on the player scoreboard. (91)
- Behind the scenes: the "Too many new games" and "Too many join attempts" pages now renew your theme and Color-blind picks for another year, as every other page does. (93)
- Behind the scenes: each shared spec helper now has one home, and locked-player specs no longer fail on a slow run. (94)
- Behind the scenes: the bots play-fit check now runs as one spec file per screen size, each well under the 8 s limit. (95)
- Behind the scenes: the spec and design system give the big screen's waiting pill sizes at the window heights the build uses. (97)
- Behind the scenes: one method lists the Sets among some cards, shared by the game-end check and the bot, and the specs share one helper for a Set's ids. (99)
- Behind the scenes: the request, model and job spec helpers written twice now live once in spec/support. (100)
- Behind the scenes: each system spec helper has one home in spec/support, the big screen height sweeps read the stylesheet's steps, and CLAUDE.md says where a shared helper lives. (101)
- Behind the scenes: spec helpers written twice, mostly in the player-screen request specs, now have one copy each. (102)

## 2026-11-25, deploy-20261125-1633

- The host can add Easy, Medium and Hard bots to a waiting room from the big screen; they show in the room with a bot mark and count as ready, but do not play yet. (68)
- A join that loses a split-second race for a color now comes back with the next free color picked, or says the room is full when that was the last one. (74)
- A locked-out player's name and score on your phone's scoreboard are now easy to read in both themes. (76)
- Going Back to Onset from another site now shows the theme and card colors you picked meanwhile in another tab, with the settings menu closed. (77)
- Your theme and Color-blind picks now last a year on iPhone and Safari too, instead of lapsing after a week. (78)
- An error page you come back to with Back or Forward shows the theme you picked meanwhile, or follows your device again. (87)
- Behind the scenes: the ready, Start game and Play again limits are checked before the room is looked up, and the in-game limits gain specs for broadcasts and cookie-less counts. (79)
- Behind the scenes: the theme and big screen fit tests now check the Game mode toggle itself, the light name error border, and the join link and QR size at every window. (80)
- Behind the scenes: the spec names every answer a screen action can get, says a late submit is judged against the room's current claim, and the design system gives the tray slot number its built 24px. (82)
- Behind the scenes: the theme specs share one set of cookie, color, meta and no-reload helpers. (84)
- Behind the scenes: the rate limit and stale claim spec helpers each live in one place. (85)
- Behind the scenes: specs build their players with one helper that takes the room's next free color. (86)

## 2026-11-20, deploy-20261120-1251

- The error pages (such as page not found) now use Onset's own light and dark colors, following your device or the theme you picked in Onset. (42)
- In the dark theme, faint gray text and the borders of the room code and name fields are easier to read. (46)
- On a big screen 800 to 999px tall, such as a 1280×800 or 1440×900 laptop, all 8 players show in the Players list, clear of the settings button. (67)
- On the big screen, the waiting room's room code, QR code and player pills and the game-over podium now shrink to fit shorter windows, down to 1280×720, with the QR code never under 160px. Eight players with long names can still run past the bottom of the waiting room. (72)
- Behind the scenes: the server now refuses a join that does not take one of the 8 player colors still free, so a script can no longer push a room past 8 players. (54)
- Behind the scenes: the spec's list of markup hooks names everything the settings menu, invite, card picking, countdown and telemetry controllers rely on. (58)
- Behind the scenes: the player screen no longer computes an unused copy of the claim. (59)
- Behind the scenes: a script sending game actions far faster than anyone can tap is now refused for the rest of the minute, without slowing the table. (60)
- Behind the scenes: the database itself now refuses two players with the same name in one room, a guard behind the join page's own check. (61)
- Behind the scenes: the static error pages write their theme colors once as CSS variables, and their specs follow the app's theme colors. (63)
- Behind the scenes: specs now cover the dark theme's disabled labels and borders and the light theme's muted text, and the theme spec helpers are shared. (64)
- Behind the scenes: the design system's quote of the SPEC visual system matches SPEC again. (65)
- Behind the scenes: the spec's list of routes names every answer a screen action can get besides "no content", and points to the rate limits. (66)

## 2026-11-19, deploy-20261119-1509

- Escape now closes the open settings menu even after a click on its blank space. (51)
- A theme or card colors picked in another tab now show on the next page you open by a link or Back, not only after a reload. (52)
- A late or repeated Start game or Play again tap no longer reshuffles a running game or wipes the scores. (55)
- A SET! call still running when the game ends can no longer reopen the game or change the scores; an End game tap during a call does nothing, so tap it again once the call is judged. (56)
- Behind the scenes: the card palette, the color marks and the theme colors are each written in one place, which the cards and the settings menu read. (50)
- Behind the scenes: the design system matches what is built, and tests cover the browser color after a theme pick, the settings menu closed after Back and the tray slot's card edge. (53)
- Behind the scenes: the glossary defines the current claim and says only it is ever judged. (57)

## 2026-11-16, deploy-20261116-1720

- The How to play page uses its full 944 px for content, with the side padding outside it, and its running text is capped to a comfortable line length. (39)
- Cards now come in Set's classic red, green and purple, and a Color-blind option in Settings switches them to blue, orange and magenta with a small mark in two corners that tells the colors apart. (41)
- The landing, the join page and How to play now come in a light theme too, following your device or your pick in a new settings menu. (43)
- The player screen comes in a light theme too, following your device or your pick in the settings menu, which opens from a button by the room code; the greyed-out No Set button is easier to read. (44)
- The big screen has a settings button in its bottom-right corner and a light theme for every state. (45)
- Behind the scenes: the design records now match where the built settings menu opens and its size, and system specs pin where it opens. (49)

## 2026-10-25, deploy-20261025-1730

- Starting a game no longer leaves the big screen or a player screen stuck on the waiting state when two updates arrive out of order. (34)
- The waiting roster and player count no longer fall one join behind when two players join at once. (36)
- A Submit button lets you send your three cards as soon as they are picked, instead of waiting out the 15 seconds. (37)
- Behind the scenes: the comment on Player#seen! gives SPEC §7's reason for skipping callbacks, a heartbeat broadcast shows nothing new. (35)
- Behind the scenes: a Submit that never reaches the server now unfreezes the claiming screen even when a room update redrew it meanwhile. (38)

## 2026-10-21, deploy-20261021-2026

- Countdown rings show the same time left on every screen, even on a device whose clock is off. (32)
- Behind the scenes: the server logs how late a SET! call arrived when it loses the race to another player's claim. (33)

## 2026-10-19, deploy-20261019-2027

- Behind the scenes: the spec now describes the telemetry and its custom events, nothing changes for players. (31)

## 2026-10-17, deploy-20261017-1810

- Behind the scenes: tests now cover where the How to play Back link goes, and a variable got a clearer name. (29)
- Behind the scenes: the How to play page names its player screen link more clearly in the code. (30)

## 2026-10-17, deploy-20261017-0058

- Behind the scenes: spec wording fixes, nothing changes for players. (27)
- Behind the scenes: the spec now describes the How to play page's Back link, nothing changes for players. (28)

## 2026-10-16, deploy-20261016-0229

- The byline no longer makes the landing, How to play and join pages scroll. (26)
- Behind the scenes: the spec and glossary give the right claim and lockout times and say who can refuse a No Set call. (25)

## 2026-10-16, deploy-20261016-0139

- Any player can refuse a No Set call once per board, and after a refusal nobody can call No Set for 15 seconds. (21)

## 2026-10-16, deploy-20261016-0106

- Picking a third card no longer submits right away: you can change your picks until the claim time runs out, and they are judged then. (19)
- After a wrong or timed-out claim you are locked out for 15 seconds, as long as a claim lasts. (20)
- On a computer, the room code sits right under the cards, lined up with them. (22)
- Cards you pick during a claim stay picked when the screen redraws. (23)
- The landing, How to play and join pages have a "by joaotorr.es" byline at the bottom. (24)

## 2026-10-12, deploy-20261012-2206

- On a narrow desktop window, the landing's example cards no longer cover the start game form. (18)

## 2026-10-12, deploy-20261012-2151

- Striped cards keep their stripes on a computer after you tap a card. (01)
- The big screen shows one QR code, only while waiting, and the room code fits on a laptop screen. (02)
- The big screen has a "Join from this computer" link that opens the join page in a new tab. (03)
- The join form picks the first free color for you. (04)
- SET! stays on top of the player screen in every state, the No Set countdown included. (05)
- Tapping a card on the player screen while nobody is claiming calls SET! and picks that card. (06)
- The player screen's game over shows the full standings, with your row highlighted. (07)
- The landing has one "Start a game" button with a standard or first-to-5 choice, and takes you to your own join form, with the option to use that screen as the big screen instead. (08)
- The player screen's waiting room lets you invite others with the room code, a link to copy or share, a QR code and a "Show on a big screen" link. (10)
- Play again on the player screen is a vote: the game restarts once every player has voted. (11)
- How to play explains that everyone plays on their own phone or computer, with the big screen optional. (13)
- In portrait, the player screen shows the whole game during play: every player's score, the board and the deck. (14)
- In landscape, the player screen shows the board, every player's score and SET! side by side, with no sideways scroll. (15)
- On a computer, the player screen shows a board-sized layout, with the scores and SET! in a side column. (16)
- The big screen's Start game and Play again buttons are a darker green, so their white text is easier to read. (17)
- Behind the scenes: the spec describes playing on your own devices, with the big screen optional. (12)
