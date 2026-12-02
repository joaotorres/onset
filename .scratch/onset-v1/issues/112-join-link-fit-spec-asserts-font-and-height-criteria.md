# 112: Join link fit spec asserts font and height criteria

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 103. Behind the scenes: the join link's fit spec only checks an upper bound, so two acceptance criteria of 103 have no assertion: the link keeps the default sans font family, and it stays 24px from 1080px tall up. Add both as computed-style assertions to the big screen fit spec, and check under 768px tall that `text-[13.8px]` with `leading-6` (24px, where `text-sm` gave 20px) does not grow the hero.

## Comments
