# 266: Create a room from the TV screen with one press, hosted by the first person to join

Status: split
Kind: visual
Blocked by:
Priority: normal
Feature: TV screen
Model:
Effort:
Changelog:
Split: yes

## Request

Create a room from the TV screen with one press, hosted by the first person to join. The user tried `/tv` in the TV's browser version and finds typing a code with the remote clumsy: the aim is as little typing on the TV as possible.

Settled with the user on 2026-12-25:

- `/tv` opens with a **Create a room** button already focused, so one press of the remote's OK creates the room and shows its QR and code. The code form stays below it, for rooms created elsewhere. This replaces 257's decision that Room code takes focus as `/tv` opens; after "Room not found" the field may still take it.
- It works in Chromium 69, as the rest of the TV screen does, so creating a room from there is open to old browsers. Opening `/tv` alone creates nothing.
- The TV is not the host. The first person to join the room becomes its host, on their own device, with the host's controls. Today the host is the browser that created the room (its `host_game` cookie).
- Starting stays as it is: the ready vote starts the game and the Play again vote restarts it. No Start game on the TV.
- The game options (Standard or First to 5, Win by 2, Hide scores, Deck levels) are picked by the host on their own phone while the room is waiting. Changing them after the room is created is new. The TV has no option controls. Chosen over two buttons on the TV (Standard, First to 5) and over a room that is always Standard.
- SPEC's TV screen section says the screen "shows a room and controls nothing": this changes that for creating a room only.

## Comments

Design gap: SPEC still describes the TV screen, the host and the game options as they were before this request, and nothing in it describes a Create a room button on `/tv` or a control that changes a room's options. What the Request settles needs writing into SPEC, not asking: the focused **Create a room** button with the code form below it, a room created from an old browser, the first person to join as host, the ready vote as the only start on the TV, and the options on the host's phone while waiting. The sentences it contradicts: TV screen ("It shows a room and controls nothing", **Room code** takes focus as the page opens, "Enter the code of a room. Create one on a phone or computer first.", the routes that skip `allow_browser`); §5 `406` ("nothing to tap but its code form"); §4 `host_player_id` ("The host is the browser that created the room") and `hide_scores`, `deck_levels` and `win_by_two` ("fixed for its life"); "The choice" in Hide scores, Deck levels and Win by 2 ("nothing changes it afterwards"); §8 Join page ("Hosting stays with the browser"); and the glossary's Host, TV screen, Hide scores, Deck levels and Win by 2. What neither the Request nor SPEC decides, for triage, so that a brief does not have the design tool invent it:

**Whose options can change.** The Request says the host picks the options on their own phone while the room waits. It does not say whether that covers only rooms created on a TV or every room, a landing's included.

**1.** Every waiting room's host, on their own player screen, the control opening on the options the room has (recommended): one rule and one screen to draw, and a host who picked wrong on the landing can fix it.

**2.** Only a room created on a TV: every other room keeps its options for life, but two hosts' waiting screens then differ for a reason no player can see.

**How a pick is applied.** Mode (Standard or First to 5), Win by 2, Hide scores and Deck levels. SPEC §8 Landing shows Win by 2 only while First to 5 is selected.

**3.** Each pick applies at once, like a bot's level: the tapped option takes the pending look, and every screen shows the change by broadcast (recommended). Win by 2 shows only under First to 5 and goes off when the host picks Standard. The room starts as Standard with everything off. No Save to forget before the last ready vote starts the game.

**4.** The host sets them and presses Save: one change for the room to see, but a game can start with the picks unsaved.

**Ready votes when an option changes.** Players may already have tapped I'm ready.

**5.** Votes stay (recommended): adding a bot keeps them too, and nobody has to tap twice.

**6.** Votes clear: everyone agrees to the rules they will play, but each change makes the whole room tap again.

**What the others see of the options.** SPEC has a line on the waiting screens for Hide scores, Deck levels and Win by 2, and none for a plain First to 5 room.

**7.** The three lines come and go as the host picks, and a First to 5 room without Win by 2 still says nothing (recommended): as rooms read today, with nothing new to fit on the TV or the big screen.

**8.** A line for First to 5 as well, on every waiting screen: clearer now that the mode can change, but one more line inside every Fit rule.

**Who is told about the host.** Nothing tells the first person to join that they became the host, and nothing on the TV says the options are on their phone.

**9.** The TV says it while the room is empty, in one line where the ready line stands ("The first to join picks the game options"), and the host's phone shows it by the options control being there (recommended): the room learns it at the one moment it matters. Triage writes the exact words and says whether they take the place of "Need at least 2 players" until someone joins.

**10.** Neither says anything: nothing to add, but someone at the TV looks there for the options.

**The first joiner's join page.** SPEC §8 gives the creator's browser a **Use this screen as the big screen instead** link under Join. In a room created on a TV, no browser is host until someone joins.

**11.** The first joiner's page is the ordinary one with no such link, and they become host as their join is saved, so of two joins at the same moment one is host (recommended): opening the page and leaving never takes the host's place.

**12.** The first browser to open the join page becomes host and sees the link: someone who opens it and never joins leaves the room with no host.

**Card colors when creating.** The choice sits on the code form, and Create a room is pressed before reaching it.

**13.** One Card colors choice serves both buttons: Create a room and Show the room each keep the one marked (recommended). With one press the room shows in the colors this TV used last, Classic on its first visit.

**14.** The choice belongs to the code form only, and Create a room uses the saved colors: a choice marked but not sent is lost.

**When creating is refused.** SPEC §5 limits room creation to 10 a minute per IP and brings the landing back with "Too many new games. Try again in a minute." `/tv` has no place for it.

**15.** `/tv` comes back with the same words by the Create a room button, which takes focus again (recommended): the same limit and words as the landing, and OK tries again.

**16.** The words show in the code field's error line: no new place, but under a field the user never touched.

**Focus after "Room not found".** The Request leaves it open ("the field may still take it").

**17.** The Room code field takes it (recommended): the person was typing a code, as today.

**18.** Create a room takes it on every load: one rule, but a mistyped code costs extra presses on the remote.

Also for triage, with no effect on the drawing: the new words for the line under the "TV screen" heading, which sends people to a phone or computer to create a room; whether Enter in the code field could press Create a room, if both buttons share a form; whether the options a host changes while waiting become their last game options (Accounts); and how `game_created` (§17) is sent for a room created on a TV, whose pages load no telemetry.

Gap settled in triage, 2026-12-25: SPEC gains TV screen, The start page, Creating a room and Who hosts it, and a new section, Options while waiting; §4, §5, §6, §7, §8, §10, §17, the three options, Accounts and the glossary follow. No brief yet: the ticket waits for its design pass.

Decided for you: the host of every waiting room can change its options on their own player screen, rooms started on the landing included, because it is one rule and one screen, and a wrong pick on the landing can be fixed. Instead of: only in rooms created on a TV.

Decided for you: each option applies the moment it is tapped and every screen shows it; Win by 2 shows only under First to 5 and goes off with Standard; a TV room starts as Standard with everything off. Instead of: a Save button, with which a game could start with the picks unsaved.

Decided for you: ready votes stay when an option changes, because adding a bot keeps them too. Instead of: clearing them, so the whole room taps again.

Decided for you: the waiting screens show the same three option lines as today, coming and going with the picks, and a First to 5 room without Win by 2 still says nothing, because it adds nothing to fit. Instead of: a line for First to 5 as well.

Decided for you: a TV room nobody has joined says "The first to join picks the game options" where "Need at least 2 players" stands, until the first join, because that is when the room needs to know it. Instead of: saying nothing, or both lines.

Decided for you: the first person whose join is saved becomes host, by the form or straight in, and their join page is the ordinary one that says nothing about hosting, because opening the page and leaving then never takes the host's place. Instead of: the first browser to open the join page. Nobody else becomes host if they leave, as in a landing room today.

Decided for you: the options control is on the host's player screen only, because the Request puts it on their phone. Instead of: on the big screen too, as the bot controls are.

Decided for you: one Card colors choice serves Create a room and Show the room, because one press then shows the colors this TV used last. Instead of: the choice belonging to the code form only.

Decided for you: a refused create brings `/tv` back with "Too many new games. Try again in a minute." by Create a room, which takes focus, and creating from a TV shares the landing's limit of 10 a minute, because it keeps that protection as it is. Instead of: a limit of its own, or the words under the code field.

Decided for you: after "Room not found" the Room code field takes focus, and Enter in that field always shows the room, never creates one, because the person was typing a code. Instead of: focus on Create a room on every load.

Decided for you: the line under "TV screen" reads "Create a room, or enter the code of one made on another device.", because the old one sent people elsewhere to create one. Instead of: "Enter the code of a room. Create one on a phone or computer first."

Decided for you: neither a TV room nor an option changed while waiting becomes a logged-in player's last game options, because those are how they last started a room on the landing. Instead of: saving each change.

Decided: an additive migration adds `games.first_joiner_hosts` (boolean, default false, not null), true from a TV create until the first person's join, because an empty `host_player_id` also describes a landing room whose creator has not joined, where a stranger must not become host. Instead of: reading it from `host_player_id`.

Decided: `POST /tv` creates the room and `PATCH /games/:code/options` changes the options, with the `host_game` check, the waiting check inside the lock and a limit of 30 a minute of its own, because the bot controls work so. Instead of: opening `POST /games` to old browsers.

Decided: a TV room's `game_created` is sent from its first person's player screen with their `player_joined`, with a new `created_from` property, and `game_option_changed` is a new event, because the TV loads no telemetry. Instead of: loading it there. A room nobody joins sends none.

Decided: an option change is not read out by the live region, because the option lines are there to read and the host hears the tapped option's own state. Instead of: a new announcement.

Decided: the brief `20261225-266` asks for six new boards and leaves the older ones of the same built screens as they are (`tv-code-1080-dark` and `tv-wait-720-dark`, built by 260 to 264; `top-wait-p8-dark`, `top-wait-l7-light`, `top-wait-c8-dark`, `roster-wait-c8-tall-light` and `win-wait-p8-light`), the code being the truth for the parts it does not touch, because the new boards draw those screens again with the change in place. Instead of: redrawing the older boards from the code first.

Design proposes: the button on the "You're in" line and the title of what it opens both read "Game options", and the button that closes it reads "Done".

Design proposes: opening Game options puts the keyboard focus on the selected mode choice, and closing it puts the focus back on the button.

Design proposes: Done and Escape close Game options, and a tap outside it does not, as Show QR works.

Design proposes: the host can close Game options while a choice is still being saved; the choice still applies.

Design proposes: the options sit behind the Game options button on every window, computers included, never laid open on the waiting screen. SPEC, Options while waiting, allows the button only "On a window with no room for it", so that sentence is reworded.

Decided: v31 redraws the TV start page (`/tv` only): the field and its message end at 43.6vh (was 38vh) and both columns start 6.2vh down (were 14 and 17vh), because Create a room and its message line stand above the card. Instead of: keeping v30's 38vh, which leaves no room for them.

Decided: v31 makes Create a room the start page's one `blue-600` button and turns Show the room gray and 9vh tall (was `blue-600`, 10vh), because the page now has two ways in and one is first. Instead of: two blue buttons.

Decided: v31 moves the start page's Card colors out of the card, on a `gray-900` track (was `gray-950`), because the choice goes with both ways in. Instead of: leaving it in the card with the code, where it reads as part of that way only.

Decided: v25's rule that no choice takes a pending look gets one exception, the choices in the Game options sheet, because they are saved on the server as they are picked. The landing's choices and the settings menu's stay as they are. Instead of: a pending look on every choice.

Decided: in the Game options sheet the Win by 2 row's 44px stay empty with Standard, because the sheet then never changes height under a finger. Instead of: the landing's rule, where the row is absent and what is below it moves; the landing keeps it.

Decided: the handoff doc marks the `tv-*` boards of 257 built, because 260 to 264 are deployed. Instead of: leaving them as exploring until 266 is done.

Triage, 2026-12-25: the five Design proposes above are settled in SPEC, Options while waiting, all as proposed, and the work is split.

Decided for you: the button on the "You're in" line and the sheet it opens both read "Game options", and the sheet closes with "Done", because those are the glossary's word and Show QR's. Instead of: other words, or an icon.

Decided for you: the options sit behind the Game options button on every window, computers included, because the host then finds them in one place and the roster keeps its rows. Instead of: laid open on a computer's waiting screen.

Decided for you: Done and Escape close Game options and a tap outside does not, as Show QR works. Instead of: a tap outside closing it.

Decided for you: Game options can be closed while a pick is still being saved, and the pick still applies, because it was already sent. Instead of: holding it open until the answer.

Decided: opening Game options focuses the selected mode choice and closing it focuses the button, because a keyboard user then never loses their place. Instead of: focus on Done, as nothing there is risky to change.

Decided: split into two, the host's Game options first and creating a room on the TV screen after it, because it is two screens and more than one session, and the TV's line promises the first to join a control that must be there. Instead of: one ticket, or the TV first.

Decided: Security yes on both parts, because one lets the host cookie change a room and the other gives that cookie to a person who did not create the room. Instead of: only on the second.

Decided: Priority normal, because rooms can already be made on another device and shown on the TV; the owner's requests build first anyway. Instead of: high.

Split into 267, 268.
