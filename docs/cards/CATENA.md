# La catena: dal video alla carta

```
 GUARDA ─▶ ASCOLTA+GUARDA ─▶ FILTRA ─▶ COLLOCA ─▶ VERIFICA FONTE ─▶ SCRIVE ─▶ SCENA ─▶ GIUDICI ─▶ PR
 fetch.py   media.py          filter.py  generate.py (placer, scout, writer, critic, scenes.py)    card_check · critico · TypeSafe   proprietario
```

Workflow: `.github/workflows/leads.yml` (spento finché la variabile `LEADS_NIGHTLY` non è `true`). Ogni passo che fallisce viene **saltato e scritto nel report**: la notte non si blocca mai.

| # | Passo | Cosa / modello | Costo stimato | Tempo | Se fallisce |
|---|---|---|---|---|---|
| 1 | **Guarda** | YouTube Data API: ultimi video dei canali in `channels.json`, punteggio = visualizzazioni / mediana del canale, top N | gratis (quota ~1 500 unità/notte su 10 000) | < 1 min | canale saltato, retry con backoff |
| 2 | **Ascolta + guarda** (`--media`) | yt-dlp: solo audio + video ≤360p in cartella temporanea, cancellata subito. Sottotitoli esistenti prima; altrimenti Whisper | sottotitoli 0 · Whisper API **~$0,006/min** (10 min ≈ $0,06) · faster-whisper locale 0 | 1–3 min/video | si torna a titolo + descrizione; tetto `--max-asr-dollars` |
| 3 | **Fotogrammi** | ffmpeg, cambi di scena, 6–10 JPEG 480px | 0 | secondi | nessun fotogramma, solo testo |
| 4 | **Filtra** | Claude Haiku 5.5 (vision; Sonnet 5.5 a scelta) legge trascrizione + fotogrammi: affermazioni sorprendenti, verificabili, con cifre, + suggerimento `visual`. Scarta opinioni, pubblicità, doppioni della banca | ~$0,01–0,02/video (Haiku) | ~10 s/video | video scartato con motivo; tetto `--max-tokens` |
| 5 | **Colloca** | placer di `generate.py`: materia, filone, tipo, difficoltà, o rifiuto motivato | < $0,01/lead | Batch API | lead nel report, mai nella banca |
| 6 | **Verifica fonte** | scout: link della descrizione prima, 3 ricerche, 4 pagine. Il video non è mai la fonte | ~$0,03/carta | Batch | niente fonte → niente carta |
| 7 | **Scrive** | writer + gate (`check.py`) | ~$0,01 | Batch | rifiutata dal gate |
| 8 | **Scena/immagine** | `scenes.py`, usa il suggerimento `visual`; un giro di riparazione | ~$0,01 | Batch | carta senza scena |
| 9 | **Giudici** | `card_check` (grafica), critico (1 ricerca), TypeSafe ultimo sguardo | ~$0,01 + TypeSafe | minuti | dubbia → `tool/cards/review/` per una persona |
| 10 | **PR** | pull request con report (video letti/tenuti/scartati, costi) | 0 | — | — |

**Totale indicativo**: 15 video/notte con media e Whisper ≈ $1–2 di trascrizione + modello, più ~$0,05 per carta scritta (Haiku). Con solo sottotitoli: sotto $1.

## Cosa serve dal proprietario
- Secret GitHub: **`YOUTUBE_API_KEY`** (Google Cloud → YouTube Data API v3), `ANTHROPIC_API_KEY` (c'è già), `OPENAI_API_KEY` solo se `LEADS_ASR=openai`, `TYPESAFE_API_KEY` per l'ultimo sguardo.
- Variabili: `LEADS_NIGHTLY=true` per accendere; `LEADS_MEDIA=true` per audio/fotogrammi; `LEADS_ASR` (`captions-only` | `openai`); `LEADS_BUDGET` (dollari per notte, default 5).
- Interruttori: `LEADS_YOUTUBE` / `LEADS_INSTAGRAM` / `LEADS_TIKTOK` = `off`. Instagram e TikTok sono predisposti ma spenti: elencare i post di un account richiede l'API della piattaforma o una sessione, decisione tua.
- Rischio termini d'uso accettato: se una piattaforma obietta, si spegne il suo interruttore.
- Leggere e unire la PR del mattino.
