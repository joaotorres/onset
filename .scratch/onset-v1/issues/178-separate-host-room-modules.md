# 178: One HostRoom module per spec type

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 154. `spec/support/system/host_room.rb` and `spec/support/requests/host_room.rb` both define `module HostRoom`, so Ruby reopens one module and each spec type includes the other's helpers: request specs get `host_joins`, `host_big_screen` and `join_as`, system specs get `host_room`, and `spec/requests/players/claim_profile_spec.rb`'s local `join_as` shadows the system one. Give each spec type's module its own name and fix the system file's header comment to match.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
