# 169: One pill-parts-whole check in the waiting fit helper

Status: held
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 153. The waiting fit helper in `spec/support/system/play_area_fit.rb` checks the pill parts are held whole twice, once in Ruby (`expect_pill_parts_whole`) and once in the waiting misfits script, with the pill parts selector list written in both: keep one check and one selector list, as ticket 167 did for the inside-the-board check.

## Comments
