"""The watcher: sources → (media: listen + look) → filter → leads.json,
for tool/cards/generate.py --leads.

  python3 tool/leads/watch.py --fake --out leads.json      # no keys, no network, canned videos and model
  python3 tool/leads/watch.py --dry-run                    # says what would run, calls nothing
  python3 tool/leads/watch.py --out leads.json --max-videos 20 --max-tokens 400000 --media
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import fetch as F  # noqa: E402
import filter as FL  # noqa: E402
import media as M  # noqa: E402
import platforms as S  # noqa: E402

HERE = Path(__file__).parent


def load_state(path: Path) -> set[str]:
    try:
        return set(json.loads(path.read_text())["seen"])
    except Exception:  # noqa: BLE001
        return set()


def save_state(path: Path, seen: set[str]) -> None:
    path.write_text(json.dumps({"seen": sorted(seen)[-5000:]}, indent=1) + "\n")


def report(st: dict) -> str:
    lines = ["## Watcher", "",
             f"- platforms: {', '.join(st['platforms']) or 'none'} · source errors: {len(st['errors'])}",
             f"- videos in: {st['videos']} · with media: {st['media']} · leads kept: {st['kept']} · rejected: {len(st['rejected'])}",
             f"- tokens: {st['tokens']} · cost estimate: ${st['cost']} (model ${st['model_cost']}, transcription ${st['asr_cost']})"]
    reasons: dict[str, int] = {}
    for r in st["rejected"]:
        reasons[r["reason"]] = reasons.get(r["reason"], 0) + 1
    lines += [f"  - {k}: {n}" for k, n in sorted(reasons.items(), key=lambda x: -x[1])]
    lines += [f"- source error {e['channel']}: {e['error']}" for e in st["errors"]]
    return "\n".join(lines) + "\n"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=Path("leads.json"))
    ap.add_argument("--report", type=Path)
    ap.add_argument("--state", type=Path, default=HERE / "state.json")
    ap.add_argument("--channels", type=Path, default=HERE / "channels.json")
    ap.add_argument("--max-videos", type=int, default=20)
    ap.add_argument("--max-tokens", type=int, default=400_000)
    ap.add_argument("--max-asr-dollars", type=float, default=2.0)
    ap.add_argument("--model", default=FL.MODEL, help="filter model (vision): claude-haiku-5-5 or claude-sonnet-5-5")
    ap.add_argument("--media", action="store_true", help="download audio + low-res video, transcribe, extract frames")
    ap.add_argument("--fake", action="store_true", help="canned videos and model, no keys, no network")
    ap.add_argument("--dry-run", action="store_true", help="say what would run, call nothing")
    a = ap.parse_args(argv)

    cfg = json.loads(a.channels.read_text())
    on = [n for n, src in S.ADAPTERS.items() if src.enabled(cfg.get(n, {}))]
    seen = load_state(a.state)
    asr = os.environ.get("LEADS_ASR", "captions-only")
    if a.dry_run:
        print(f"would watch {', '.join(on) or 'nothing'}; top {a.max_videos} unseen ({len(seen)} seen); "
              f"media={'on' if a.media else 'off'} (ASR {asr}); filter {a.model} under {a.max_tokens} tokens → {a.out}")
        return 0
    if not a.fake:
        missing = [k for k in ("ANTHROPIC_API_KEY",) + (("YOUTUBE_API_KEY",) if "youtube" in on else ())
                   if not os.environ.get(k)]
        if a.media and (gone := M.tools_ready()):
            missing += gone
        if missing:
            print(f"missing {', '.join(missing)}: nothing fetched", file=sys.stderr)
            a.out.write_text("[]\n")
            return 0

    errors, rejected, videos = [], [], []
    if a.fake:
        videos = F.fake_videos()
    else:
        for n in on:
            for v in S.ADAPTERS[n].videos(cfg[n], seen, top=a.max_videos, errors=errors):
                v["platform"], v["_media"] = n, a.media and cfg[n].get("media", True)
                videos.append(v)
        videos = sorted(videos, key=lambda v: v["score"], reverse=True)[:a.max_videos]

    asr_cost, with_media = 0.0, 0
    for v in videos:
        if a.fake:
            v["transcript"], v["transcript_source"] = "", "fake"
            v["frames"] = ["ZmFrZQ=="] if a.media else []
            continue
        if not v.get("_media"):
            continue
        if asr_cost >= a.max_asr_dollars:
            errors.append({"channel": v["channel"], "error": "transcription budget reached, text only"})
            asr_cost_mode = "captions-only"
        else:
            asr_cost_mode = asr
        try:
            with tempfile.TemporaryDirectory(prefix="leads-") as tmp:  # deleted after each video
                asr_cost += M.enrich(v, asr_cost_mode, Path(tmp))
                with_media += 1
        except Exception as e:  # noqa: BLE001 - falls back to title + description
            errors.append({"channel": v["channel"], "error": f"media {v['id']}: {str(e)[:150]}"})

    reader = FL.FakeReader() if a.fake else FL.ClaudeReader(a.model)
    leads = FL.filter_videos(videos, reader, FL.bank_titles(), max_tokens=a.max_tokens, rejected=rejected)
    a.out.write_text(json.dumps(leads, indent=1, ensure_ascii=False) + "\n")
    if not a.fake:
        save_state(a.state, seen | {v["id"] for v in videos})
    mc = reader.cost()
    text = report({"platforms": on, "errors": errors, "videos": len(videos), "media": with_media,
                   "kept": len(leads), "rejected": rejected, "tokens": reader.tokens_in + reader.tokens_out,
                   "model_cost": mc, "asr_cost": round(asr_cost, 4), "cost": round(mc + asr_cost, 4)})
    print(text)
    if a.report:
        a.report.write_text(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
