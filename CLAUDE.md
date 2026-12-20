# Astute

## Anything the owner may want to tune goes through the server

The owner's rule, 20 December 2026: from now on, what can be changed without
a build must be. When a change adds or touches something he may want to
adjust later (a size, a height, a gap, a count, a threshold, a delay, a
wording, an order, which cards or shelves show), read it from the remote
document instead of fixing it in the code:

- a number: `RemoteNumber` (lib/remote/knobs.dart), declared in
  `tool/remote/parts/app_knobs.json` and listed in `docs/REMOTE.md`;
- a switch: `RemoteFlag`, declared and listed the same way;
- words: the remote strings; a screen's order or content: its part of the
  remote document (`remote/*.json`, checked by `tool/remote/check.py`).

Keep the build's own value as the fallback, give the number a safe range,
and say plainly to the owner when something cannot be made remote (a new
screen, a new gesture) and so needs a build.
