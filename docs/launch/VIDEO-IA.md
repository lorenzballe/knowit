# Video fatti tutti con l'IA: come, con cosa, con quali ganci

> Ricerca del 21 dicembre 2026. Le fonti sono in fondo. Quasi tutte sono blog
> di chi vende strumenti: i numeri sono indicazioni, non dati sicuri. Prezzi e
> modelli cambiano ogni mese: ricontrollarli prima di pagare.
> Il generatore delle carte è spiegato in `tool/marketing/README.md`; cosa può
> fare l'IA nelle carte è in `docs/cards/HIGGSFIELD.md`.

## L'idea in una riga

La gente vuole **sentirsi intelligente e dimostrarlo**. Ogni video la mette
alla prova con una carta vera di Astute, le lascia il tempo di rispondere, le
chiede quanto è sicura, le dà la risposta con il perché, e mostra che Astute fa
questo ogni mattina. Lo slogan: **«Everyone wants to look smart. Astute makes
you actually sharp.»**

## La regola che tiene tutto in piedi

L'IA fa **la faccia, la voce, l'atmosfera**. I **fatti** vengono sempre dalla
carta (domanda, risposta, perché, fonte), mai dall'IA. Le **scritte** si
mettono al montaggio, mai dentro le immagini dell'IA (le sbaglia). È la stessa
regola di `docs/cards/HIGGSFIELD.md`.

## Il formato: «il personaggio che ti interroga» (20–30 secondi)

Un personaggio fisso, sempre lo stesso, in stile animazione 3D: per esempio un
robottino (un gufo no: è Duolingo). Ogni giorno fa la domanda del giorno.

| Secondi | Cosa si vede | Cosa si sente | Fatto con |
|---|---|---|---|
| 0–2 | Primo piano del personaggio che guarda in camera. Scritta grande: il gancio | Il personaggio dice il gancio | Veo 3.1 (immagine di riferimento + battuta tra virgolette) |
| 2–6 | Il personaggio fa la domanda. Scritta: la domanda | La domanda | Veo 3.1, seconda clip, stessa immagine di riferimento |
| 6–9 | Conto 3-2-1 sopra il personaggio che aspetta. Scritta: «How sure are you?» | Un ticchettio | Veo 3.1 (clip muta) + montaggio |
| 9–15 | La risposta: la carta vera che si gioca, o una scena d'atmosfera | Il personaggio dice la risposta | `card_video.cjs` (carta) o Veo (scena senza scritte) |
| 15–22 | Il perché in una frase, con la fonte scritta piccola | Il perché | Veo 3.1, o la voce sola sopra la carta |
| 22–27 | Il telefono vero con Astute aperta su Oggi | «Five like this every morning. Astute.» | Registrazione dello schermo (vera, non IA) |
| 27–28 | Di nuovo il primo piano del personaggio | — | così il video riparte da capo |

Perché il telefono vero alla fine: un creatore su Indie Hackers ha fatto 69.000
visualizzazioni e 20 follower, perché il video mostrava l'idea e non l'app.

## Passo per passo

### Una volta sola: il personaggio
1. **Il disegno.** Con Nano Banana (le immagini di Gemini,
   `tool/media/gemini.py image`) si fanno 3 immagini dello stesso personaggio:
   di fronte, di lato, mentre fa un gesto. Sfondo semplice, luce morbida, stile
   3D da film d'animazione, originale (nessun personaggio esistente).
2. **La voce.** Una voce fissa: ElevenLabs (la più naturale) o la voce di
   Gemini. La stessa faccia non garantisce la stessa voce: la voce si sceglie
   una volta e si tiene.
3. **La prova.** Tre clip di prova con le stesse immagini. Se il personaggio
   cambia faccia da una clip all'altra, si prova Kling 3.0 o Seedance 2.0.

### Ogni giorno: un video
1. **La carta.** Una carta disegnata della banca, mai usata prima.
2. **Il copione,** che scrive Claude dalla carta: gancio, domanda, risposta,
   perché in una frase, chiusa. Al massimo 60 parole.
3. **Le clip parlate** con Veo 3.1, una per battuta, da al massimo 8 secondi:
   - l'immagine di riferimento del personaggio;
   - nel prompt: chi è, cosa fa, poi la battuta tra virgolette;
   - un solo personaggio che parla per clip (la sincronia delle labbra riesce
     molto più spesso);
   - inquadratura a mezzo busto o primo piano.

   Modello di prompt:
   > Medium close-up of [personaggio: sempre la stessa descrizione], soft
   > studio light, 3D animated film style, looking into the camera, curious
   > expression. He says: "Smart people get this one wrong. Ready?"
4. **La carta che si gioca:**
   `node tool/marketing/card_video.cjs <id> --out <cartella>`
5. **Il telefono vero:** una registrazione dello schermo di Astute su Oggi (si
   fa una volta e si riusa).
6. **Il montaggio,** in CapCut o in automatico con ffmpeg:
   - la scritta del gancio grande dal primo fotogramma;
   - sottotitoli automatici, grandi, parola per parola;
   - un cambio d'immagine ogni 2–3 secondi;
   - musica bassa dalla libreria "Commercial" di CapCut;
   - niente d'importante nella quinta parte in basso (lì ci sono i pulsanti
     delle app).
7. **La pubblicazione** sulle tre app, con l'etichetta "contenuto IA" accesa
   (TikTok la chiede per i contenuti realistici, YouTube ha la sua casella).

## Tutti i ganci

Quelli con ★ hanno bisogno di un numero vero: da PostHog per le carte di
Astute, o da una fonte per un fatto noto. Senza il numero vero non si usano.

**Sfida, per chi vuole sentirsi intelligente**
1. Smart people get this one wrong.
2. Can you get this right on the first try?
3. This question splits a room in half.
4. You have three seconds.
5. Most people answer this too fast.
6. ★ 68% of Astute players got this wrong.
7. ★ Only 1 in 5 gets this right. Are you the one?
8. Answer before he does.

**Quanto sei sicuro (solo Astute ce l'ha)**
9. Don't just answer. Say how sure you are.
10. Being right isn't enough. Being sure is the test.
11. You're 90% sure? Let's see.
12. Guessing doesn't count. How sure are you?
13. Comment your answer and how sure you are.

**Curiosità**
14. This sounds wrong, but it's true.
15. The answer is not what you think.
16. Nobody explained this to you in school.
17. You've seen this a thousand times and never noticed.
18. Your teacher got this wrong.

**Da dire agli altri (la riga "da portare al bar" delle carte)**
19. Say this at dinner and everyone will think you're a genius.
20. The fact that wins every pub quiz.
21. Send this to the smartest person you know.
22. Use this to win your next argument.

**Serie e abitudine**
23. Daily question #14.
24. ★ Day 14 of asking a question only 1 in 3 get right.
25. One question a day until you're sharper than your friends.

**Il personaggio (punto di vista)**
26. ★ POV: a robot asks you the question that stumps most adults.
27. POV: you finally know the answer.
28. I asked an AI the hardest question in this app. Now I'm asking you.

**Chiusa e commenti (alla fine, non come gancio)**
29. Answer + how sure you are 👇
30. Five like this every morning. Astute.

## «Fatto bene»: la lista prima di pubblicare

- [ ] Il gancio è scritto grande nel primo fotogramma e detto entro mezzo secondo.
- [ ] Nessuna immagine ferma per più di 2–3 secondi.
- [ ] Sottotitoli grandi, parola per parola.
- [ ] Un'idea sola, una carta sola.
- [ ] Una pausa per rispondere prima della risposta.
- [ ] Tutti i fatti vengono dalla carta, e la fonte è scritta.
- [ ] Nessuna scritta dentro le immagini dell'IA.
- [ ] Alla fine si vede l'app vera sul telefono.
- [ ] La fine si ricollega all'inizio.
- [ ] Sotto i 30 secondi.
- [ ] Etichetta "contenuto IA" accesa.
- [ ] Nessuna percentuale inventata.

## I rischi

- **La gente è stanca dei video IA fatti male.** Secondo Kapwing, il 59% dei
  video mostrati a un account TikTok nuovo era roba IA di bassa qualità.
  Un'app che vende intelligenza non può sembrare spazzatura: meglio un video
  al giorno fatto bene che cinque fatti in serie.
- **YouTube non paga i video fatti in serie con lo stampino.** A noi non
  importa guadagnare dai video, ma dice cosa viene penalizzato.
- **Sora non c'è più** (OpenAI l'ha chiuso nel 2026): non costruirci sopra.

## Cosa serve per partire

- **La chiave Gemini** nell'ambiente (`generativelanguage.googleapis.com`):
  apre immagini (Nano Banana), clip parlate (Veo 3.1) e voce, tutte con
  `tool/media/gemini.py`. Con quella Claude può fare il video intero da qui.
- Facoltativa: **ElevenLabs**, per una voce più naturale.
- Costo stimato in `docs/LANCIO.md`: circa 130–190 $ al mese per 300 immagini,
  30 clip e 30 voci.

## La prova

Due settimane, un video al giorno, sempre lo stesso formato. Ogni carta esce
con tre ganci diversi, uno per gruppo: sfida, quanto sei sicuro, curiosità.
Dopo 48 ore si tiene il gancio che fa scorrere via meno persone nei primi 3
secondi. Dopo 14 giorni si guarda anche chi porta più visite a `/get`.

## Fonti

- Veo 3.1 e personaggi che parlano: [Montagea](https://montagea.com/blog/veo-dialogue-protocol-speaking-shots/), [GlobalGPT](https://www.glbgpt.com/hub/how-to-make-characters-speak-in-veo-3-1-the-ultimate-guide-to-dialogue-audio-lip-sync/), [Banana Thumbnail](https://blog.bananathumbnail.com/veo-31/), [Atlas Cloud](https://www.atlascloud.ai/blog/ai-updates/veo-3.1-prompt-guide), [Memons](https://memons.ai/veo-prompts-dialogue)
- Canali fatti tutti con l'IA: [Kompozy](https://kompozy.io/ai-video-generation/youtube-shorts-with-ai), [Flowjam](https://www.flowjam.com/blog/how-to-make-a-faceless-youtube-channel-with-ai-2026), [LearnWithHasan](https://learnwithhasan.com/guide/how-to-make-faceless-youtube-shorts-with-claude-code/), [Shortstack](https://shortstack.tools/stacks/faceless-channel/)
- Generatori video 2026 (Veo, Kling, Sora chiuso): [iTechGuides](https://www.itechguides.com/ai-cinematic-video-generators-for-tiktok/), [PostEverywhere](https://posteverywhere.ai/blog/7-best-ai-video-generators)
- Attori IA per la pubblicità: [Flowjam](https://www.flowjam.com/blog/best-ai-ugc-ad-tools-2026), [EnrichLabs](https://www.enrichlabs.ai/blog/ai-ugc), [Usenaive](https://usenaive.ai/blogs/best-ai-ugc-tools)
- Formati IA virali: [Dexerto, i POV storici](https://www.dexerto.com/tiktok/tiktoks-viral-ai-history-pov-trend-lets-you-go-back-in-time-in-first-person-sort-of-3137127/), [arXiv, studio sui POV storici](https://arxiv.org/html/2606.23300), [VibeClips](https://www.vibeclips.ai/blog/tiktok-ai-video-trends-2026)
- Stanchezza per i video IA: [Kompozy](https://kompozy.io/guides/ai-slop-backlash), [Business Standard](https://www.business-standard.com/technology/artificial-intelligence/url-slug-ai-social-content-creators-synthetic-influencers-authenticity-trust-126081800942_1.html)
- Ganci a sfida: [Mental Floss](https://www.mentalfloss.com/article/539510/math-puzzle-thats-driving-internet-bananas), [Reader's Digest, il test più corto](https://www.rd.com/article/worlds-shortest-iq-test/)
- Video virale senza download: [Indie Hackers](https://www.indiehackers.com/post/my-tiktok-hit-69k-views-and-got-me-20-followers-what-i-learned-88cadb0493)
