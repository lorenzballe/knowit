"""Watch: new videos on the curated channels, scored against each channel's median.

What is fetched (YouTube Data API v3, public data only, key in YOUTUBE_API_KEY):
  channels.list (uploads playlist), playlistItems.list (recent uploads),
  videos.list (title, description, view count, duration, language).
Audio, low-res video, captions and frames are handled by media.py (yt-dlp),
only when the media step is switched on — see README.md.
"""
from __future__ import annotations

import json
import os
import re
import statistics
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

API = "https://www.googleapis.com/youtube/v3/"
HERE = Path(__file__).parent


class FetchError(Exception):
    pass


def get(endpoint: str, params: dict, *, retries: int = 4, opener=urllib.request.urlopen) -> dict:
    """GET with exponential backoff on network errors, 429 and 5xx."""
    q = dict(params, key=os.environ.get("YOUTUBE_API_KEY", ""))
    url = API + endpoint + "?" + urllib.parse.urlencode(q)
    last = None
    for attempt in range(retries):
        try:
            with opener(url, timeout=20) as r:
                return json.loads(r.read().decode())
        except urllib.error.HTTPError as e:
            last = e
            if e.code not in (429, 500, 502, 503, 504):
                raise FetchError(f"{endpoint}: HTTP {e.code}") from None
        except (urllib.error.URLError, TimeoutError) as e:
            last = e
        time.sleep(2 ** attempt)
    raise FetchError(f"{endpoint}: gave up after {retries} tries ({last})")


def score(views: int, channel_views: list[int]) -> float:
    """How far a video beats its channel: views / median views (1.0 = typical)."""
    others = [v for v in channel_views if v > 0]
    if not others:
        return 0.0
    med = statistics.median(others)
    return round(views / med, 3) if med else 0.0


CHAPTER = re.compile(r"^\s*\(?(\d{1,2}:)?\d{1,2}:\d{2}\)?\s*[-–—:]?\s*(.+)$")
URL = re.compile(r"https?://[^\s)>\]]+")


def chapters(description: str) -> list[str]:
    return [m.group(2).strip() for line in description.splitlines() if (m := CHAPTER.match(line))]


def links(description: str) -> list[str]:
    seen = []
    for u in URL.findall(description):
        u = u.rstrip(".,;")
        if u not in seen and "youtube.com" not in u and "youtu.be" not in u and "patreon" not in u:
            seen.append(u)
    return seen[:10]


def to_video(item: dict, channel: dict, all_views: list[int]) -> dict:
    sn, st = item.get("snippet", {}), item.get("statistics", {})
    desc = sn.get("description", "")
    views = int(st.get("viewCount", 0) or 0)
    return {
        "id": item["id"], "channel": channel["name"], "title": sn.get("title", ""),
        "published": sn.get("publishedAt", ""), "description": desc,
        "chapters": chapters(desc), "links": links(desc), "views": views,
        "language": sn.get("defaultAudioLanguage") or channel.get("language", ""),
        "score": score(views, all_views),
    }


def channel_videos(channel: dict, *, per_channel: int = 15) -> list[dict]:
    """The channel's latest uploads, each scored against the median of that window."""
    ch = get("channels", {"part": "contentDetails", "id": channel["id"]})
    uploads = ch["items"][0]["contentDetails"]["relatedPlaylists"]["uploads"]
    pl = get("playlistItems", {"part": "contentDetails", "playlistId": uploads, "maxResults": per_channel})
    ids = [i["contentDetails"]["videoId"] for i in pl.get("items", [])]
    if not ids:
        return []
    vs = get("videos", {"part": "snippet,statistics", "id": ",".join(ids)}).get("items", [])
    all_views = [int(v.get("statistics", {}).get("viewCount", 0) or 0) for v in vs]
    return [to_video(v, channel, all_views) for v in vs]


def fetch(channels: list[dict], seen: set[str], *, top: int, errors: list) -> list[dict]:
    """New (unseen) videos across channels, best-scored first, at most `top`.
    One channel failing is recorded and skipped, never fatal."""
    out = []
    for c in channels:
        try:
            out += [v for v in channel_videos(c) if v["id"] not in seen]
        except Exception as e:  # noqa: BLE001 - one channel never stops the run
            errors.append({"channel": c.get("name"), "error": str(e)[:200]})
    out.sort(key=lambda v: v["score"], reverse=True)
    return out[:top]


def fake_videos() -> list[dict]:
    ch = {"name": "Fake Explainers", "language": "en"}
    base = [120_000, 90_000, 100_000, 80_000, 110_000]
    items = [
        {"id": "fake1", "snippet": {"title": "Why Octopuses Have Three Hearts",
         "description": "Octopuses have three hearts and blue blood.\n0:00 Intro\n1:20 Two gill hearts\nSource: https://example.org/octopus"},
         "statistics": {"viewCount": "900000"}},
        {"id": "fake2", "snippet": {"title": "Sponsored: the best VPN", "description": "Use code SAVE20"},
         "statistics": {"viewCount": "150000"}},
        {"id": "fake3", "snippet": {"title": "The Year Without a Summer",
         "description": "In 1816 Tambora's 1815 eruption cooled Europe by about 0.4–0.7 °C.\nhttps://example.org/tambora"},
         "statistics": {"viewCount": "300000"}},
    ]
    views = base + [int(i["statistics"]["viewCount"]) for i in items]
    return [to_video(i, ch, views) for i in items]
