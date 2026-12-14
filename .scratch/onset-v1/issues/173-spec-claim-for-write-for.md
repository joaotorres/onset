# 173: SPEC Data model names Player.claim_for and GameResult.write_for

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 148. SPEC §4 Data model names the methods 148 changed: the `Player` Methods line ("every public one") adds `Player.claim_for(user, session_token)` (the login claim, Accounts > Claim profile, checked against a live User in one transaction), and the Account tables add `GameResult.write_for` (rows only for Players whose User still exists).

## Comments

Closed 2026-12-14: merged into 228.
