# 135: Code step mentions the login link

Status: deployed
Kind: behavioural
Blocked by: 132
Priority: low
Feature: Accounts
Model:
Effort:
Changelog: The login code screen now tells you that you can also tap the link in the email.

## Request

Deferred from 130. On the login code step, add "You can also tap the link in the email." after "It works for 10 minutes.", as SPEC Accounts, Screens, Code step has it, once the login email carries the login link (ticket 132)

## Spec references

No spec change: SPEC Accounts, Screens, Code step already gives the sub-line as "We sent a code to EMAIL. It works for 10 minutes. You can also tap the link in the email."

- SPEC Accounts, Screens (Code step); The email (the link line, built by 132)
- `docs/design-system.md` v16: Screens > Login, code step (the sub-line, about four lines at 335px, the step fitting the first screen on a phone)

## Scope

- The code step's sub-line gains the sentence "You can also tap the link in the email." after "It works for N minutes.", in the same paragraph and the same secondary text, the email still in primary weight 600
- Only once the login email carries the link: this ticket waits on 132
- Must not touch: the code step's behaviour, its errors and waits, the email, the login link page, the email step

## Acceptance criteria

- `GET /login/code` with an email in progress shows "We sent a code to EMAIL. It works for 10 minutes. You can also tap the link in the email." as one sub-line
- At a phone width the heading, sub-line, code field, **Log in** and **Use a different email** still fit the first screen, as the existing login layout spec checks
- Nothing else on the code step changes: the field, the button, the link back, the error and wait messages

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: extend the code step's request spec assertion on the sub-line to the full sentence; keep the login layout system spec green.

## Out of scope

- Any change to the email's wording or the login link page (132)
- Showing the sentence conditionally: once 132 is built every login email carries the link

## Comments

Decided: no spec change, Kind behavioural, because SPEC Accounts, Screens, Code step already gives the full sentence and it adds words to the existing sub-line of the v16 Login, code step screen, with no new token, component or state. Instead of: a design pass.

Decided: Blocked by 132, because the sentence must only show once the login email carries the link (130's Decided line). Instead of: building it now.

Decided: the same flaw lives only in the code step's sub-line: the email's own link line is 132's scope and the email step and login link page say nothing of the link by SPEC. Instead of: a wider scope.

Decided: Priority low, a one-sentence copy addition. Instead of: normal.
