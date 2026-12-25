# Onset

Real-time multiplayer Set. Each player plays on their own device; a shared big screen is optional.

## Language

### Screens

**Player screen**:
One player's own view of a game, on a phone or a computer, from which they call SET!, pick cards and vote.
_Avoid_: Controller, phone, remote

**Big screen**:
An optional shared display of a game, such as a TV or laptop the whole table can see. It is not a player.
_Avoid_: Board, TV, host screen

**TV screen**:
The big screen's simpler version, at `/tv`, for smart TV browsers too old for the big screen. Its start page creates a room with one press, or opens one by its code, and holds the card colors choice; the room it then shows has no controls, only a link back to the start page. The TV is never the host: the first person to join is.
_Avoid_: TV mode, lite big screen, Chromecast

**Content page**:
A page people read rather than play on, held in the 944px content box with its prose capped at 65ch. Today How to play and the stats page.
_Avoid_: Static page, info page

**Form page**:
A page for one short task with a form, held in a 448px box: the login steps, the login link page, the name and colors page and the delete account page.
_Avoid_: Auth page, account page

**Account**:
A player's optional persistent identity: an email that logs in with a login code, so their finished games count toward their stats, with a name and preferred colors that fill in the join page, and the game options of the last room it started, which fill in the landing. Code name `User`. Playing never needs one; in a room the player is still a `Player`.
_Avoid_: Profile, member, user (in copy)

**Account links**:
The links at the top of a page, beside the settings button: Log in for a guest, Your stats and Log out for a logged-in browser. On six pages: the landing, the join page, How to play, the stats page, the name and colors page and the delete account page.
_Avoid_: Account line (the join page's line under Join), user menu

**Preferred colors**:
Up to three player colors an account holds, in order. On the join page the first one still free in the room comes selected, then the next; with a name and at least one of them saved, opening a join page joins with that color straight away. Set on the name and colors page, never by a join.
_Avoid_: Favourite colors, default color

**Login code**:
The 6-digit code Onset emails to log in, good for 10 minutes and 5 tries. The same email carries a login link, which logs in the browser that presses its Log in button.
_Avoid_: Magic link, password, OTP

**Stats**:
A logged-in player's games played, sets found, win rate and fastest claim over every finished game, kept as one result per game so they outlive the room.
_Avoid_: Profile, history, leaderboard

**Hide scores**:
A game option, chosen with the game's mode when a room is created or on the options control while it waits, that keeps every points number off every screen until the game ends. Players still see each other and their colors, scoreboards run in join order meanwhile, and the final standings are the reveal.
_Avoid_: Blind mode, secret scores (a room's mode is Standard or First to 5; Hide scores is a separate option)

**Deck levels**:
A game option, chosen with the game's mode when a room is created or on the options control while it waits, that shows how far the game is through the deck as beginning, middle or end instead of the number of cards left. It is separate from Hide scores and from the mode, so any mix is allowed.
_Avoid_: Hidden deck, deck mode (a room's mode is Standard or First to 5; Deck levels is a separate option)

**Win by 2**:
A game option for First to 5, chosen when a room is created or on the options control while it waits, under which reaching 5 points wins only with a lead of at least 2 points over every other player, so a close game goes on past 5. It belongs to the First to 5 mode and is separate from Hide scores and Deck levels.
_Avoid_: Deuce, tiebreak, overtime (a room's mode is Standard or First to 5; Win by 2 is an option of First to 5)

**Settings menu**:
The menu on every page Onset renders, all but the static error pages and the TV screen, where a player chooses how Onset looks on their browser, such as the theme or the card colors. Stored per browser, never on the player. For a logged-in browser it also links to the account's name and colors page, on the pages that carry the account links; that link stores nothing itself.
_Avoid_: Preferences, options page

**Theme**:
Dark or light, the colors every page is drawn in. Each browser picks Match device (the default), Light or Dark in the settings menu.
_Avoid_: Mode (a game's mode is Standard or First to 5), skin

**Card colors**:
The palette the cards are drawn in, picked per browser in the settings menu: Classic (red, green, purple; the default) or Color-blind (blue, orange, magenta, with a color mark on each card). A card's color feature is the same under both: only how it is drawn changes.
_Avoid_: Color-blind mode (a game's mode is Standard or First to 5), accessibility mode

**Color mark**:
The small mark the Color-blind card colors add to every card, one per color, so the colors can be told apart without seeing color.
_Avoid_: Color symbol, pattern (shading already means solid, striped, outline)

**Pressed look**:
The instant change a control shows while a finger or the mouse is down on it, on every control the app renders but plain text links and a disabled control.
_Avoid_: Active state, tap highlight

**Pending look**:
The look a tapped control takes once the request it sent has been out 100 ms, until the request answers, the next page loads, a redraw replaces the control or the request fails. It never shows the tap's result: that waits for the server.
_Avoid_: Loading state, busy state, optimistic update

### Game

**Room**:
One game, identified by its six-character room code, from waiting through play to the end.
_Avoid_: Lobby, session, match

**Host**:
The browser that created a room on the landing or, for a room created on the TV screen, the one its first person joined from, marked by its `host_game` cookie. Not a player: it gets the big screen's Start game and Play again, adds bots, changes their level and removes them, and changes the room's options while it waits, and every host action checks the cookie. The player who joins from that browser is recorded only so their player screen shows the add-bot control, the level controls, the remove controls and the options control; it grants them nothing else.
_Avoid_: Owner, admin, host player

**Bot**:
A player Onset plays itself, added (and removed) by the host while the room is waiting, at Easy, Medium or Hard, its level changeable until play starts. One can also come with the room, chosen on the landing. It only claims Sets, after a delay its level sets, and never votes.
_Avoid_: AI, computer, CPU

**Add-bot control**:
The host's three buttons, Easy, Medium and Hard, each adding one bot at that level to a waiting room, on the big screen and on the host's own player screen. Disabled, with "Room full", once every color is taken.
_Avoid_: Bot picker, level picker

**Level control**:
The host's button on each bot showing its level (the level meter's one, two or three filled bars on the host's player screen roster and on the big screen's smallest windows, the word on every other big screen), each tap moving it to the next (Easy, Medium, Hard, then Easy again) in a waiting room, the bot keeping its color and taking a name of its new level, on its pill on the big screen and on its row in the host's own player screen's roster. Never on a person, and gone once play starts.
_Avoid_: Level picker, difficulty switch

**Remove control**:
The host's button on each bot, removing that bot from a waiting room in one tap with no confirmation, on its pill on the big screen and on its row in the host's own player screen's roster. Never on a person, and gone once play starts.
_Avoid_: Kick, delete button, close button

**Options control**:
The host's control on their own player screen that changes a waiting room's game options: Standard or First to 5, Win by 2, Hide scores and Deck levels. Each pick applies at once, and it is gone once play starts. Never on the big screen or the TV screen.
_Avoid_: Game settings, settings (the settings menu is how Onset looks on a browser)

**Bot mark**:
The small bot glyph after a bot's name wherever a player's name shows. A screen reader reads it as "bot", so a bot reads apart from a person who named themselves "Easy bot".
_Avoid_: Bot icon, bot badge

**Board**:
The face-up cards in play, 12 to 18 of them.
_Avoid_: Table, grid

**Set**:
Three cards whose four attributes are each all the same or all different.

**Claim**:
A player's call of SET!, which gives them the sole right to pick three cards and submit them before the claim window closes. Only the room's current claim is ever judged: if it is never submitted, it is judged on its picks when the window closes.
_Avoid_: Call, turn

**Current claim**:
The claim a room is running: the room is playing, the claim is pending, its player holds the claim lock and it is the room's newest claim. Only the current claim takes picks, a submit (a bot's too) or its expiry; a claim left pending by an earlier game is never judged, scores nothing and costs nothing.

**Found Set**:
A correct claim's three cards, which stay on the board bordered green for 3 seconds, the board frozen, so the whole room sees the Set. Then they leave the board, and the deal puts a new card into each of their slots, where the deck and the 12-card refill allow (none on a 15 or 18-card board, where their slots close up).
_Avoid_: Found-set banner, flash

**Lockout**:
The time after a wrong or timed-out claim during which that player cannot claim again: 3 seconds for a player who lost a point by it, 15 for one at 0, who had none to lose.
_Avoid_: Penalty, cooldown

**No Set call**:
A countdown any player starts when they believe the board holds no Set; when every active player agrees, or it runs out, three more cards are dealt.
_Avoid_: Pass, skip

**Refusal**:
A player's answer to a No Set call that there is a Set to find ("There's a Set"): it cancels the call and blocks No Set for everyone for 15 seconds. One per board, no penalty.
_Avoid_: Veto, reject, objection

**Forfeit**:
A person stopping play before the game ends: they can no longer claim or vote in that game, their score is frozen and still ranked, and the others play on. The game ends at once when a forfeit leaves fewer than two players, or no person, in play. It lasts one game.
_Avoid_: Concede, resign, quit, leave (leaving is a link that takes one screen off the room, on game over screens and on the shared screens in every state, and changes nothing in the room)

**Ready vote**:
The vote each person casts to start a room (I'm ready), or to play again once it has ended (Play again). A bot casts none: it counts as voted to start from the moment it joins, so the room starts once every person has voted, and Play again waits on the active players only, which a bot never is.

**Standings**:
Every player in a room ranked by score, ties sharing a rank.
_Avoid_: Leaderboard, podium (the podium is the big screen's top three)
