# Il piano per il lancio (ottobre 2026)

> Dove siamo e cosa manca, in ordine. Si aggiorna man mano che le cose si fanno.

## Dove siamo
- **L'app è costruita:** onboarding, Oggi, Esplora con ricerca, Salvate, Profilo, percorso, paywall, widget, promemoria, 13 lingue. Gli amici sono stati tolti prima del lancio.
- **Abbonamenti:** RevenueCat collegato a iOS e Android (prodotti, offerta, entitlement `astuto_pro`, ripristino, prova gratuita).
- **Server:** Cloud Functions online, regole del database testate. Analisi con PostHog. Privacy, termini e supporto sul sito.
- **Carte:** 5.042 nella banca, ma quasi tutte "da leggere". 557 affermazioni ancora da verificare (`tool/cards/UNVERIFIED.md`).
- **Il nuovo livello di carte** (giochi, disegni, video, 3D) esiste come prototipo in `docs/cards/prototipi/`, non ancora nell'app.

## Cosa blocca l'uscita negli store, in ordine
1. **Android non si può pubblicare:** manca la chiave di firma (keystore), manca il flusso di build e caricamento su Play, mancano le impronte SHA in Firebase (senza, l'accesso con Google non funziona).
2. **Gli strumenti da sviluppatore** (`lib/debug_flags.dart`): **su iPhone è fatto.** All'avvio il telefono dice da dove è stata installata l'app: gli strumenti compaiono su TestFlight e nelle build di debug, mai a chi scarica dall'App Store, anche se il binario è lo stesso. Se il telefono non risponde entro 300 ms restano spenti. Anche la copia che installano i revisori Apple ha una ricevuta sandbox, quindi la build da mandare in revisione si fa con il flusso Codemagic **iOS · App Store (for review)**: è identica a quella di TestFlight ma costruita con `DEBUG_TOOLS=false`, e gli strumenti non ci sono proprio. **Da ottobre 2026 sono spenti in ogni build che non li chiede** con `--dart-define=DEBUG_TOOLS=true`: li chiedono solo i flussi di TestFlight (Codemagic **iOS · TestFlight** e `.github/workflows/ios-testflight.yml`), quindi la build per Google Play e quella per la revisione Apple non li hanno senza bisogno di nulla. **Già spenti sull'app web pubblica** (`deploy.yml`), dove `?debug` nell'indirizzo li riaccende per una visita.
3. **Le schede degli store** (descrizioni, parole chiave, età, privacy, screenshot nelle misure giuste) non ci sono ancora.
4. **iOS:** il file privacy `PrivacyInfo.xcprivacy` c'è, uno per l'app e uno per il widget: dice gli stessi dati di `site/privacy.html` e perché l'app legge `UserDefaults`. Le risposte al questionario privacy di App Store Connect sono quelle (il "Privacy Report" che Xcode genera dall'archivio le elenca). Da fare una volta il gruppo app `group.com.astuto.app`, la chiave certificato fissa, gli abbonamenti "pronti" e allegati alla versione.
5. **Rischi in revisione:** il pulsante di accesso con email è visibile ma non funziona; il lavoro notturno delle carte (`cards.yml`) fallisce dal 21 settembre.

## Da ricordare: le carte belle da vedere (da fare dopo, non adesso)
- **Prima del lancio togliere le carte con disegni brutti** (`"disabled": true` nel loro JSON). Esempio del proprietario: `science-tunnel-or-bridge`, con il disegno piccolo e schiacciato in una striscia, un grande spazio vuoto sopra, scritte minuscole e «active fault» sull'acqua invece che sulla faglia. Secondo esempio: `technology-one-hammer-tunnel` (il colpo in banca), con il disegno affollato e confuso (coriandoli sparsi come terreno, scatole e scritte messe a caso, contatore in carattere da programmatore), spazio vuoto sotto. Terzo caso, il più grave: `technology-tatara-steel-race` (le spade giapponesi), dove il disegno non si carica proprio e la carta resta tutta azzurra con solo la domanda: controllare tutte le carte che sul telefono restano vuote. Quarto esempio: `science-tatara-heat` (la temperatura del forno tatara), brutta soprattutto sullo scaffale del giorno finito: forno come un rettangolo marrone pieno, termometro vuoto e sproporzionato, numeri in carattere da programmatore, spazio vuoto sotto.
- **Togliere o riparare le carte che fanno il flick** (lampeggiano o si ridisegnano quando compaiono o al tocco).
- **Ogni carta deve avere un voto di quanto è bella da vedere, prima e dopo averla girata**, dato da TypeSafe sulle foto (`tool/cards/card_check.cjs` + `tool/quality/last_look.py --shots`), e il voto resta scritto nella carta (un campo `look` nel JSON). Da allora in poi anche le carte nuove della notte vengono fotografate e giudicate dalle foto, non solo dalle parole.
- **Le sfumature di colore sulle carte:** in passato alcune carte avevano lo sfondo non uniforme, con variazioni di colore. Non rimetterle a tutte: il proprietario dirà quali carte specifiche le riavranno.
- **Impaginazione nel riepilogo del giorno** (esempio: la carta del messaggio nascosto nel film, «Can a hidden message in a film make you buy popcorn?»): il contenuto si ferma a metà e il fondo della carta resta vuoto invece di essere riempito bene. Domanda per TypeSafe: «il contenuto riempie la carta in modo equilibrato, o lascia un fondo vuoto?». Controllare le carte sia aperte sia nel riepilogo del giorno finito.
- Alle domande di TypeSafe sulle foto va aggiunta «il disegno è piccolo o schiacciato in una striscia?» e «un'etichetta è sul pezzo sbagliato del disegno?».

## L'ordine dei lavori
| # | Cosa | Chi | Tempo |
|---|---|---|---|
| 1 | Build sicure: pulsante email nascosto (fatti: strumenti solo su TestFlight, file privacy iOS) | Claude | ½ giorno |
| 2 | Portale Apple: gruppo app, chiave certificato, abbonamenti; una build TestFlight provata da capo a fondo | Proprietario, con istruzioni | ½–1 giorno |
| 3 | Android: keystore nuovo, build e caricamento su Play (traccia interna, senza `DEBUG_TOOLS`), SHA in Firebase, modulo "Sicurezza dei dati" | Claude + proprietario per le console | 2–3 giorni |
| 4 | Schede degli store: testi, parole chiave, screenshot | Claude (skill `aso-*`, `mk-*`) | 2–3 giorni |
| 5 | Contenuti: verificare le affermazioni rimaste, riparare `cards.yml` | Claude | 2–4 giorni |
| 6 | Invio: iOS in revisione, Android prima in test chiuso | Proprietario | — |
| 7 | **Dopo il lancio:** le carte nuove nell'app (formati come widget Flutter, video, poi il resto) | Claude | 4–8 settimane |

## Immagini, video e voce con l'IA
- **Google (una chiave sola):** immagini (Nano Banana), clip (Veo), voce. È l'unico servizio già raggiungibile da qui. Strumento pronto: `tool/media/gemini.py`. Serve la chiave `GEMINI_API_KEY` nei segreti dell'ambiente.
- **Recraft:** illustrazioni con uno stile fisso per ogni materia, anche in vettoriale. Va aggiunto `api.recraft.ai` alla rete.
- **ElevenLabs:** la voce migliore per le carte video, musica ed effetti. Skill `el-*` installate; va aggiunto `api.elevenlabs.io` alla rete e `ELEVENLABS_API_KEY` ai segreti.
- **Higgsfield:** installato con le sue skill, ma bloccato dalla rete (`higgsfield.ai`, `*.higgsfield.ai`).
- Costo stimato per 300 illustrazioni, 30 clip e 30 voci al mese: **circa 130–190 $**.
- Regola: l'IA dà atmosfera, mai fatti, mai scritte (vedi `docs/cards/HIGGSFIELD.md`).
