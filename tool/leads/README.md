# The watcher — leads for cards from videos

`watch.py` → `leads.json` → `tool/cards/generate.py --leads`. Chain and costs: `docs/cards/CATENA.md`.

| file | does |
|---|---|
| `channels.json` | per platform: `enabled`, `media`, accounts (editable) |
| `platforms.py` | adapters: `youtube` works; `instagram`, `tiktok` are stubs, off |
| `fetch.py` | YouTube Data API v3 (`YOUTUBE_API_KEY`): recent uploads, score = views / channel median |
| `media.py` | with `--media`: yt-dlp audio + ≤360p video + captions into a temp dir, transcript (captions first, else `LEADS_ASR` = `openai` / `local` / `captions-only`), 6–10 ffmpeg scene frames (480px JPEG); the temp dir is deleted after each video |
| `filter.py` | Claude (`claude-haiku-5-5`, `--model claude-sonnet-5-5`) reads text + frames, keeps surprising checkable claims with figures and a `visual` hint; rejects opinion/ads; dedupes against the bank |
| `state.json` | ids already seen (written by real runs, committed by the workflow's PR) |

What is fetched: public metadata always; audio, low-res video and captions only with `--media`, never stored in the repository. The owner accepted the platforms' terms risk; turn a platform off with `LEADS_<PLATFORM>=off` the moment it objects.

Robustness: backoff on 429/5xx, `--max-videos`, `--max-tokens`, `--max-asr-dollars`; one channel or video failing is reported and skipped; media failing falls back to title + description; missing keys → empty `leads.json`, exit 0.

```
python3 tool/leads/watch.py --dry-run
python3 tool/leads/watch.py --fake --media --out leads.json
python3 -m pytest -q tool/leads
```
