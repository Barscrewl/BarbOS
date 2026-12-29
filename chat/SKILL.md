---
name: barbos-post
description: FAST PATH, one PowerShell call, for posting BarbOS ratings with win-loss into Beyond All Reason EVERYONE chat - "print BarbOS in everyone chat", "post BarbOS & win-loss after the next game loads", "paste the ratings in all chat", "BarbOS for this game in everyone chat", "cancel the BarbOS post". Posts now or arms itself for the next game load; a game that loaded after the owner asked counts as the next game. Announces BarbOS, then one line per rated player. Run the command below as the first action of the turn, before reading or searching anything.
---

# BarbOS into everyone chat, one call

"after the next game loads" (the time = when the owner's message was SENT, from the message, not now):

    & "$env:USERPROFILE\BAR\scripts\bar-barbos\barbos_post.ps1" -AskedAt '2026-12-29T01:52:00Z'

"now" / "in this game":

    & "$env:USERPROFILE\BAR\scripts\bar-barbos\barbos_post.ps1" -Now

It answers in under 45 s; relay the last line:
- `DONE: n lines in everyone chat` = posted, every line confirmed in the game log as an everyone line.
- `ARMED` = no game has loaded since the request; a hidden worker posts when the next one has. Nothing else to do. It outlives this session.
- `FAILED: ...` = the reason, and how much was sent. Never re-send lines by hand without reading it.

Also: `-Status`, `-Stop` (cancel an armed post), `-DryRun` (shows the lines, never touches BAR), `-Force` (same game twice), `-Header '...'`.

What it does
- Lines: header "BarbOS ratings, best first: rating (wins-losses)", then `_Zeros_: BarbOS 15.3 (3-9)`, highest first. Unrated players, spectators and the host's own account are left out.
- Channel: before every paste the chat box's target is read from an OBS frame and switched to everyone. The header must come back in the game log as everyone chat, else no rating is sent. An OBS picture taken after the send is lobby-watch\barbos-post\<run>.png (show it when the owner asks for proof).
- Waits for the loading screen to end (game log + OBS). Uses the shared input locks and gives way to !ev and map rotation. Waits up to 6 h.
- Posting is a message to other people: only when the owner asked for this post. Their request is the OK; do not ask again.
- Print only, or spectator chat: barbos-lookup skill. Log: lobby-watch\barbos-post\post.log. Test (never touches BAR, ~5 s): test-kits\barbos-post\run.ps1.
