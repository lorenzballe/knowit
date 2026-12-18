"""Source adapters: one interface per platform. Each returns videos as dicts
(id, url, channel, title, description, chapters, links, views, language, score).

A platform runs only if channels.json lists it as enabled AND its kill switch
env var is not set to "off" (LEADS_YOUTUBE / LEADS_INSTAGRAM / LEADS_TIKTOK).
"""
from __future__ import annotations

import os

import fetch as F


class Source:
    name = ""

    def enabled(self, cfg: dict) -> bool:
        return bool(cfg.get("enabled")) and os.environ.get(f"LEADS_{self.name.upper()}", "on") != "off"

    def videos(self, cfg: dict, seen: set[str], *, top: int, errors: list) -> list[dict]:
        raise NotImplementedError


class YouTube(Source):
    name = "youtube"

    def videos(self, cfg, seen, *, top, errors):
        vs = F.fetch(cfg.get("channels", []), seen, top=top, errors=errors)
        for v in vs:
            v["url"] = f"https://www.youtube.com/watch?v={v['id']}"
        return vs


class Stub(Source):
    """Instagram / TikTok: same interface, disabled by default. yt-dlp accepts
    their post URLs, so media.enrich works once this lists posts; listing an
    account's recent posts needs the platform's API or a logged-in session,
    which is the owner's call. Until then it records why it did nothing."""

    def videos(self, cfg, seen, *, top, errors):
        errors.append({"channel": self.name, "error": "adapter is a stub: no posts listed"})
        return []


class Instagram(Stub):
    name = "instagram"


class TikTok(Stub):
    name = "tiktok"


ADAPTERS = {s.name: s for s in (YouTube(), Instagram(), TikTok())}
