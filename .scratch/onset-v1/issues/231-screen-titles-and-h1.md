# 231: Page titles and an h1 for the landing, join page, player screen and big screen

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: The home page, join page, player screen and big screen each have their own browser tab title and a main heading for screen readers.

## Request

Give the landing, join page, player screen and big screen their own page titles, and an h1 on the join page, player screen and big screen (.scratch/onset-v1/reviews/a11y-20261214.md §3)

From the accessibility audit a11y-20261214 (WCAG 2.4.2, 1.3.1, 2.4.6). The four screens all fall back to the layout's "Onset" title; the join page has no heading, the player screen has an h2 only while waiting, the big screen an h2 only when ended. The audit suggests an sr-only h1 where no visible text fits, and keeping the title outside the broadcast targets so it does not change on every update.

## Spec references

- Shared: 8. Views & UX, "Page titles and headings" (new, this ticket)
- Shared: 7. Realtime: Action Cable + Turbo Streams > Hooks that must survive any markup change (the hook roots the title and h1 stay outside: unchanged)
- 8. Join page, 8. Player screen, 8. Big screen (the screens named: unchanged)

## Scope

- Landing view (`lobbies/new`): sets its title, "Onset · Set, played live in the room". Its h1 (the wordmark) stays as it is
- Join page view (`players/new`): sets its title, "Join room CODE · Onset", on every render of the page (the form, a re-render with errors, a full room, Continue as NAME). The "Joining room" line and the code under it become one h1 holding both, each line keeping its current classes (for example as two block spans), so the page looks exactly as before and the heading reads "Joining room CODE"
- Player screen view (`controllers/show`): sets its title, "Room CODE · Onset", and renders an h1 "Room CODE" with the `sr-only` class inside `main` and outside `#controller_status`, so every state carries it and no broadcast replaces it. The existing h2 "You're in" in the waiting state stays
- Big screen view (`games/show`): sets its title, "Big screen · Room CODE · Onset", and renders an `sr-only` h1 "Room CODE" inside `main` and outside every hook root (`#board`, `#scoreboard`, `#announcement`, `#start_button`, `#room_tile`). The **Players** label above the scoreboard changes from `<p>` to `<h2>` with the same classes; the stylesheet's `[data-big-screen] [data-players] > p` rule follows it to `> h2`, so the label looks as it did in both the wide and the small-window layouts. The ended state's h2 headline stays
- The layout's `"Onset"` fallback title stays, for safety
- Must not touch: the content and form pages' titles and h1s (already their own), the hook roots and their partials, the existing h2s, the settings menu, `lang` (230), live regions (232), the join page colour picker (237)

## Acceptance criteria

- `GET /` has the title "Onset · Set, played live in the room" and still exactly one h1, the wordmark
- `GET /games/:code/players/join` has the title "Join room CODE · Onset" (CODE being the room's code) and exactly one h1, whose text, with whitespace squished, is "Joining room CODE"; a re-render after a failed join (for example a name already in the room) has the same title and h1
- `GET /games/:code/controller` with a player cookie has the title "Room CODE · Onset" and exactly one h1, text "Room CODE", class `sr-only`, not a descendant of `#controller_status`, in a waiting room and in a playing room alike
- `GET /games/:code` has the title "Big screen · Room CODE · Onset" and exactly one h1, text "Room CODE", class `sr-only`, not a descendant of `#board`, `#scoreboard`, `#announcement`, `#start_button` or `#room_tile`, waiting and playing alike; inside `[data-players]` the "Players" label is an `h2`
- The partials the broadcasts render (`games/_board`, `games/_scoreboard`, `games/_announcement`, `games/_room_tile`, `players/_controller_status`) contain no h1 and no `<title>`
- The join page, the player screen and the big screen look as before: the existing system specs for their layouts and fit (the big screen's small-window and rail-fit specs among them) stay green

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- A request spec, `spec/requests/page_titles_spec.rb`, covering the four criteria above for titles and h1s: parse with `Nokogiri::HTML(response.body)`, read `at_css("title").text`, count `css("h1")`, and check the h1 has no ancestor matching the hook ids (`h1.ancestors("#controller_status")` empty, and the same for the big screen's hook ids); the player screen in a waiting and a playing room, the join page on GET and after a refused POST, the big screen's Players label as `[data-players] > h2`

## Out of scope

- Headings for the player screen's playing and game over bodies, or the big screen's playing state, beyond the h1 (the audit asks for the h1 only, with the existing h2s left as they are)
- Changing the content or form pages' titles, a meta description or Open Graph tags
- Changing the title as the game moves on (it stays one per page, by design)
- Announcing state changes (232)

## Comments

Decided: SPEC Shared: 8. Views & UX gains a "Page titles and headings" paragraph naming every title and h1, because a screen reader user notices both, so gate 1 wants them in the spec. Instead of: "No spec change".

Decided: the big screen's title is "Big screen · Room CODE · Onset" and the player screen's "Room CODE · Onset", because a computer with both open (Join from this computer, Show on a big screen) would otherwise show two tabs with one name, which is what WCAG 2.4.2 asks to avoid. Instead of: "Room CODE · Onset" on both, as the audit suggested.

Decided: the landing's title is "Onset · Set, played live in the room", brand first since it is the public page found in search (§8, Search engines), its words the tagline's first sentence. Instead of: keeping the bare "Onset".

Decided: the player screen and the big screen get an sr-only h1 "Room CODE" outside every broadcast target, because their visible room code shows only in some states and inside replaced regions, so a visible h1 there would come and go with the state. Instead of: making the visible "Room CODE" text the h1.

Decided: the join page's two lines become one h1 with the same look, and the big screen's Players label an h2 (the audit names it in the same finding), the stylesheet rule on it following the tag. Instead of: an sr-only h1 on the join page beside the visible lines.

Decided: Priority normal, because the four screens stay usable and the content pages already have titles and h1s, but WCAG 2.4.2 and 1.3.1 are Level A. Instead of: high, kept for 229.

Decided: Feature "Accessibility", shared with 229, 230 and the other audit tickets. Instead of: "Page layout".

Decided: no other page needs the fix: the search found every other page view (How to play, the stats page, the login steps, the login link pages, the name and colors and delete account pages) already sets its title and has an h1, so the scope is the four screens. Instead of: a sweep of every view.
