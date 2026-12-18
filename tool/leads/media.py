"""Listen and look: for each kept video, audio + low-res video into a temp dir
(yt-dlp), a transcript (captions first, else Whisper), 6–10 scene-change frames
(ffmpeg). Everything lands in a TemporaryDirectory that is deleted after the
video is processed; nothing is ever written into the repository.

Env:
  LEADS_ASR       captions-only (default) | openai | local | fake
  OPENAI_API_KEY  for LEADS_ASR=openai; OPENAI_BASE_URL for any compatible server
  LEADS_ASR_MODEL whisper-1 (openai) or small (local faster-whisper)
"""
from __future__ import annotations

import base64
import glob
import json
import os
import re
import shutil
import subprocess
import urllib.request
from pathlib import Path

WHISPER_PER_MIN = 0.006
MAX_FRAMES, MIN_FRAMES = 10, 6


def run(cmd: list[str], timeout: int = 600) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, check=True)


def download(url: str, tmp: Path, *, max_minutes: int = 30) -> dict:
    """Audio-only + ≤360p video + any captions (manual or auto), into tmp."""
    base = ["yt-dlp", "--no-playlist", "--quiet", "--no-warnings",
            "--match-filter", f"duration < {max_minutes * 60}", "-o", str(tmp / "%(id)s.%(ext)s")]
    run(base + ["-f", "bestaudio[abr<=96]/bestaudio", "-x", "--audio-format", "mp3",
                "--write-subs", "--write-auto-subs", "--sub-langs", "en.*,it.*", "--sub-format", "vtt", url])
    run(base + ["-f", "worstvideo[height>=240][height<=360]/worst[height<=360]", "-o",
                str(tmp / "video.%(ext)s"), url])
    files = {p.suffix: p for p in tmp.iterdir()}
    subs = sorted(tmp.glob("*.vtt"))
    return {"audio": files.get(".mp3"), "video": next(iter(tmp.glob("video.*")), None),
            "captions": subs[0] if subs else None}


def vtt_text(path: Path) -> str:
    out, last = [], ""
    for line in path.read_text(encoding="utf-8", errors="ignore").splitlines():
        if "-->" in line or not line.strip() or line.startswith(("WEBVTT", "Kind:", "Language:")):
            continue
        line = re.sub(r"<[^>]+>", "", line).strip()
        if line and line != last:
            out.append(line)
            last = line
    return " ".join(out)


def duration_min(path: Path) -> float:
    try:
        r = run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)], 60)
        return float(r.stdout.strip()) / 60
    except Exception:  # noqa: BLE001
        return 0.0


def transcribe(audio: Path | None, captions: Path | None, mode: str) -> tuple[str, str, float]:
    """(text, how, cost$). Captions always win; then the configured ASR."""
    if captions:
        return vtt_text(captions), "captions", 0.0
    if not audio or mode == "captions-only":
        return "", "none", 0.0
    if mode == "openai":
        base = os.environ.get("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
        boundary = "leadsboundary"
        body = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"model\"\r\n\r\n"
                f"{os.environ.get('LEADS_ASR_MODEL', 'whisper-1')}\r\n--{boundary}\r\n"
                f"Content-Disposition: form-data; name=\"file\"; filename=\"a.mp3\"\r\n"
                f"Content-Type: audio/mpeg\r\n\r\n").encode() + audio.read_bytes() + f"\r\n--{boundary}--\r\n".encode()
        req = urllib.request.Request(base + "/audio/transcriptions", data=body, headers={
            "Authorization": f"Bearer {os.environ.get('OPENAI_API_KEY', '')}",
            "Content-Type": f"multipart/form-data; boundary={boundary}"})
        with urllib.request.urlopen(req, timeout=600) as r:
            text = json.loads(r.read())["text"]
        return text, "whisper-api", round(duration_min(audio) * WHISPER_PER_MIN, 4)
    if mode == "local":
        from faster_whisper import WhisperModel  # optional dependency
        segs, _ = WhisperModel(os.environ.get("LEADS_ASR_MODEL", "small")).transcribe(str(audio))
        return " ".join(s.text.strip() for s in segs), "faster-whisper", 0.0
    raise ValueError(f"unknown LEADS_ASR {mode}")


def frames(video: Path | None, tmp: Path) -> list[Path]:
    """6–10 small JPEGs at scene changes; evenly spaced if the cut detector finds too few."""
    if not video:
        return []
    out = tmp / "frames"
    out.mkdir(exist_ok=True)
    common = ["-vsync", "vfr", "-q:v", "6", "-frames:v", str(MAX_FRAMES)]
    run(["ffmpeg", "-loglevel", "error", "-i", str(video), "-vf",
         "select='gt(scene,0.35)',scale=480:-2", *common, str(out / "s%02d.jpg")])
    got = sorted(out.glob("s*.jpg"))
    if len(got) < MIN_FRAMES:
        mins = max(duration_min(video), 0.1)
        fps = MAX_FRAMES / (mins * 60)
        run(["ffmpeg", "-loglevel", "error", "-i", str(video), "-vf", f"fps={fps:.5f},scale=480:-2",
             *common, str(out / "e%02d.jpg")])
        got = sorted(out.glob("*.jpg"))
    return got[:MAX_FRAMES]


def b64(paths: list[Path]) -> list[str]:
    return [base64.b64encode(p.read_bytes()).decode() for p in paths]


def tools_ready() -> list[str]:
    return [t for t in ("yt-dlp", "ffmpeg", "ffprobe") if not shutil.which(t)]


def enrich(video: dict, mode: str, tmpdir: Path) -> float:
    """Adds transcript, transcript_source and frames (base64) to video in place. Returns cost."""
    got = download(video["url"], tmpdir)
    video["transcript"], video["transcript_source"], c = transcribe(got["audio"], got["captions"], mode)
    video["frames"] = b64(frames(got["video"], tmpdir))
    return c
