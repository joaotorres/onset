# 204: bin/screens: a screenshot matrix of every screen in every mode

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Add bin/screens: a screenshot matrix of every screen in every state (landing, join, waiting with and without bots, playing, claim, voting, ended, settings, How to play, stats, form pages), player screen and big screen, at phone portrait (375x667, 390x844), phone landscape (844x390, 667x375) and desktop (1280x720, 1440x900, 1920x1080), gathered into one scrollable HTML contact sheet, so the owner can audit every screen in every mode.

The owner tested on a phone after deploying and found several screens look off: elements out of proportion, some situations broken. The big screen opened on a phone in portrait overlaps its panels and stacks "Scan or open onset.joaotorr.es" one letter per line. The waiting roster on phone landscape puts bots side by side and the player alone on the next row, with a gap before each check. The app should work well on a computer and on a phone, portrait and landscape.

The matrix comes first: the owner reviews it and notes what is off, and those notes plus the shots become a design brief for the fixes, filed as its own request afterwards. The tool is rerun after each fix.

Kind is behavioural: a developer tool whose contact sheet only the owner sees, with no app screen of its own to design.

## Comments
