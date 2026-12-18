"""Filter: Claude reads a video's text (title, description, chapters, transcript)
and looks at its frames; keeps surprising, checkable claims with figures, each
with a `visual` hint (a diagram, a demo) when the frames show one.

Model: claude-haiku-5-5 by default (--model claude-sonnet-5-5 for a sharper eye),
key ANTHROPIC_API_KEY. Rejects opinion, ads, vague claims, and anything too
close to a card already in tool/cards/bank.
"""
from __future__ import annotations

import difflib
import json
import re
import time
from pathlib import Path

MODEL = "claude-haiku-5-5"
BANK = Path(__file__).resolve().parents[1] / "cards" / "bank"
PRICE = {"claude-haiku-5-5": (1.0, 5.0), "claude-sonnet-5-5": (3.0, 15.0)}  # $/Mtok, report only
CHUNK = 12000  # characters per chunk; frames go with the first chunk only

SYSTEM = """You read the public text of an explainer video (title, description, chapters,
transcript) and may see a few of its frames. Extract at most 3 claims that are SURPRISING,
CHECKABLE against a public source, and carry a figure (number, date, quantity). Reject:
opinion, advice, sponsorship/ads, self-promotion, vague claims, claims with no figure.
For each claim, if the frames show something that explains it visually (a diagram, a map,
a demonstration, a comparison), describe it in one line in "visual", else "".
Answer ONLY JSON:
{"claims":[{"idea":"one paragraph, the claim as the video states it","figures":["..."],"visual":""}],
 "rejected":"short reason if no claims"}"""

LEADS_KEYS = ("id", "video", "title", "channel", "idea", "figures", "links", "language", "visual",
              "platform", "video_id", "views_ratio", "channels")


def norm(s: str) -> str:
    return re.sub(r"[^a-z0-9 ]+", " ", s.lower()).strip()


def bank_titles(bank: Path = BANK) -> list[str]:
    out = []
    for f in bank.glob("*/*.json"):
        try:
            c = json.loads(f.read_text(encoding="utf-8"))
            out.append(norm(c.get("question", "") + " " + c.get("answer", "")[:160]))
        except Exception:  # noqa: BLE001
            continue
    return out


def is_duplicate(text: str, known: list[str], threshold: float = 0.6) -> bool:
    t = norm(text)
    tw = set(t.split())
    for k in known:
        kw = set(k.split())
        if tw and kw and len(tw & kw) / min(len(tw), len(kw)) < 0.3:
            continue
        if difflib.SequenceMatcher(None, t, k).ratio() >= threshold:
            return True
    return False


def video_text(v: dict) -> str:
    parts = [f"Title: {v['title']}", f"Channel: {v['channel']}", "Description:", v.get("description", "")]
    if v.get("chapters"):
        parts += ["Chapters:"] + v["chapters"]
    if v.get("transcript"):
        parts += [f"Transcript ({v.get('transcript_source', '')}):", v["transcript"]]
    return "\n".join(parts)


def chunks(text: str, size: int = CHUNK) -> list[str]:
    return [text[i:i + size] for i in range(0, len(text), size)] or [""]


def to_lead(v: dict, claim: dict, n: int) -> dict:
    figures = claim.get("figures", [])
    return {
        "id": f"{v.get('platform', 'yt')}-{v['id']}-{n}",
        "video": v.get("url") or f"https://www.youtube.com/watch?v={v['id']}",
        "title": v["title"], "channel": v["channel"], "idea": claim["idea"].strip(),
        "figures": figures if isinstance(figures, list) else [str(figures)],
        "links": v.get("links", []), "language": v.get("language", ""),
        "visual": str(claim.get("visual") or "").strip(),
        # Where the idea came from and how strong it was: the card keeps them
        # as `origin` and `signal` (tool/cards/generate.py lead_origin,
        # lead_signal). One channel until leads from several are merged.
        "platform": v.get("platform", "youtube"), "video_id": str(v["id"]),
        "views_ratio": float(v.get("score") or 0.0), "channels": 1,
        **{k: claim[k] for k in ("start_s", "end_s") if isinstance(claim.get(k), (int, float))},
    }


def parse(text: str) -> dict:
    m = re.search(r"\{.*\}", text, re.S)
    return json.loads(m.group(0)) if m else {"claims": [], "rejected": "no JSON"}


class ClaudeReader:
    def __init__(self, model: str = MODEL, retries: int = 3):
        import anthropic
        self.client = anthropic.Anthropic()
        self.model, self.retries = model, retries
        self.tokens_in = self.tokens_out = 0

    def __call__(self, text: str, frames: list[str] = ()) -> dict:
        content = [{"type": "image", "source": {"type": "base64", "media_type": "image/jpeg", "data": f}}
                   for f in frames] + [{"type": "text", "text": text}]
        for attempt in range(self.retries):
            try:
                r = self.client.messages.create(model=self.model, max_tokens=800, system=SYSTEM,
                                                messages=[{"role": "user", "content": content}])
                self.tokens_in += r.usage.input_tokens
                self.tokens_out += r.usage.output_tokens
                return parse("".join(b.text for b in r.content if b.type == "text"))
            except Exception:  # noqa: BLE001
                if attempt == self.retries - 1:
                    raise
                time.sleep(2 ** attempt)
        return {"claims": []}

    def cost(self) -> float:
        pi, po = PRICE.get(self.model, PRICE[MODEL])
        return round(self.tokens_in / 1e6 * pi + self.tokens_out / 1e6 * po, 4)


class FakeReader:
    """No model: keeps a sentence with a digit, rejects ads; notes frames as visual."""
    tokens_in = tokens_out = 0

    def __call__(self, text: str, frames: list[str] = ()) -> dict:
        if re.search(r"sponsor|use code|vpn", text, re.I):
            return {"claims": [], "rejected": "advertising"}
        body = text.split("Description:", 1)[-1]
        for line in body.splitlines():
            if re.search(r"\d", line) and not re.match(r"\s*\d{1,2}:\d{2}", line) and "http" not in line:
                return {"claims": [{"idea": line.strip(), "figures": re.findall(r"\d[\d.,–]*", line),
                                    "visual": f"{len(frames)} frames seen" if frames else ""}]}
        return {"claims": [], "rejected": "no checkable figure"}

    def cost(self) -> float:
        return 0.0


def filter_video(v: dict, reader, known: list[str], rejected: list) -> list[dict]:
    leads, n = [], 0
    for i, part in enumerate(chunks(video_text(v))):
        out = reader(part, v.get("frames", []) if i == 0 else [])
        claims = [c for c in out.get("claims", []) if isinstance(c, dict) and c.get("idea")]
        if not claims:
            rejected.append({"video": v["id"], "reason": out.get("rejected") or "no claims"})
        for c in claims:
            if is_duplicate(c["idea"], known):
                rejected.append({"video": v["id"], "reason": "duplicate of bank/tonight"})
                continue
            n += 1
            leads.append(to_lead(v, c, n))
            known.append(norm(c["idea"]))
    return leads


def filter_videos(videos, reader, known, *, max_tokens: int, rejected: list) -> list[dict]:
    leads = []
    for v in videos:
        if reader.tokens_in + reader.tokens_out >= max_tokens:
            rejected.append({"video": v["id"], "reason": "token budget reached"})
            continue
        try:
            leads += filter_video(v, reader, known, rejected)
        except Exception as e:  # noqa: BLE001
            rejected.append({"video": v["id"], "reason": f"error: {str(e)[:120]}"})
    return leads
