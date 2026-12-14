# 151: Save never returns to the name and colors page, whatever the address's form

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 145. The name and colors page's check that Save never returns to the page compares the return address with "/account/edit" exactly, so a crafted return_to such as "/account/edit/" (which Rails routes to the same page) sends Save back to the page. Compare the routed path instead, ignoring a trailing slash and the query, so every address that opens the page reads as /stats.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
