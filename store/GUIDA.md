# Guida: le schede di Astute su Google Play e App Store

Tutto quello che serve è in questa cartella. Le immagini sono pronte da
trascinare, i testi pronti da copiare. Lingue: inglese (principale),
italiano, tedesco, spagnolo, francese, portoghese (Portogallo).

- **Testi:** `store/listing.md`, una sezione per lingua. Per Google Play in
  inglese e italiano c'è anche `store/play_it_en.md`, con i riquadri da copiare.
- **Immagini Google Play:** `store/google-play/<lingua>/`
- **Immagini App Store:** `store/app-store/<lingua>/`
- `<lingua>` è `en`, `it`, `de`, `es`, `fr` o `pt`.

Le immagini sono numerate (01, 02…): caricale **in quest'ordine**. Sono
otto per ogni dispositivo: Oggi, una carta da giocare, il percorso di una
materia, «Quanto sei sicuro?», la risposta col perché, i libri e i corsi,
la sfida di oggi, il tuo viaggio.

## Le misure (dicembre 2026), già rispettate

| Dove | Cartella | Misura | Quante |
|---|---|---|---|
| Google Play, telefono | `phone/` | 1080 × 1920 | 8 (il massimo) |
| Google Play, tablet 7" | `tablet-7/` | 1080 × 1920 | 8 |
| Google Play, tablet 10" | `tablet-10/` | 1440 × 2560 | 8 |
| Google Play, grafica in primo piano | `feature-graphic.jpg` | 1024 × 500 | 1 per lingua |
| Google Play, icona | `google-play/icon-512.png` | 512 × 512 | 1 per tutte |
| iPhone 6,9" | `iphone-6.9/` | 1320 × 2868 | 8 (max 10) |
| iPhone 6,5" | `iphone-6.5/` | 1242 × 2688 | 8 |
| iPad 13" | `ipad-13/` | 2064 × 2752 | 8 |

Apple oggi chiede solo il 6,9" (iPhone) e il 13" (iPad): gli altri formati
li ricava da soli. Il 6,5" serve solo se App Store Connect lo chiede
ancora; caricarlo non fa danni. `python3 store/check_listing.py`
ricontrolla misure e testi.

## Google Play Console

1. **Presenza sullo Store → Schede dello Store → scheda principale.**
   Lingua predefinita: **Inglese (Stati Uniti) – en-US**.
   - *Nome app* ← «App name» di `listing.md` (English)
   - *Breve descrizione* ← «Short description»
   - *Descrizione completa* ← «Description»
   - *Icona dell'app* ← `google-play/icon-512.png`
   - *Grafica in primo piano* ← `google-play/en/feature-graphic.jpg`
   - *Screenshot del telefono* ← tutti i file di `google-play/en/phone/`
   - *Screenshot del tablet da 7 pollici* ← `google-play/en/tablet-7/`
   - *Screenshot del tablet da 10 pollici* ← `google-play/en/tablet-10/`
   - Togli prima tutti i vecchi screenshot.
2. **Gestisci traduzioni → Aggiungi le tue traduzioni:** Italiano (it-IT),
   Tedesco (de-DE), Spagnolo (es-ES), Francese (fr-FR), Portoghese
   (pt-PT). Per ognuna: i tre testi dalla sezione della lingua in
   `listing.md`, e le immagini dalla cartella della lingua, campo per campo
   come sopra. Se Google ha già messo una traduzione automatica, toglila.
3. **Impostazioni dello Store:** categoria **Istruzione** (*Education*);
   tag: fino a 5 su quiz, cultura generale, apprendimento, scienza,
   rompicapo. Email: thebalecompany@gmail.com. Sito:
   https://astutetheapp.com
4. **Il file dell'app** (Produzione → Crea nuova release). GitHub lo prepara,
   la firma la metti tu, sul computer che ha la chiave di Google Play:
   - su GitHub apri **Actions → Android bundle**, l'ultima riga con la
     spunta verde, e in fondo alla pagina scarica **astute-aab-1.0.3-18**,
     o quello col numero più alto (resta lì sette giorni; se non c'è più,
     «Run workflow» lo rifà);
   - sul computer, nella cartella del progetto:
     `bash tool/release/firma_android.sh`. Prende da solo l'ultimo file
     scaricato, toglie la firma di prova, mette la tua e dice dove ha messo
     il file da caricare;
   - *Note di rilascio* ← «What's New» / «Novità» di ogni lingua (massimo
     500 caratteri, già rispettato).
5. **Contenuti dell'app** (menu in basso a sinistra):
   - *Norme sulla privacy:* https://astutetheapp.com/privacy
   - *Annunci:* **No, l'app non contiene annunci.**
   - *Accesso all'app:* tutte le funzioni sono disponibili senza accesso;
     Astute+ è un abbonamento (nessuna credenziale da dare).
   - *Classificazione dei contenuti* (questionario IARC): categoria
     «Riferimento, notizie o istruzione»; a violenza, paura, sesso,
     linguaggio, droghe, gioco d'azzardo: **No**. Interazione tra utenti:
     **No** (nessuna chat, le note restano private). Acquisti digitali:
     **Sì**. Posizione condivisa con altri utenti: **No**. Risultato
     atteso: PEGI 3 / Tutti.
   - *Pubblico di destinazione:* **13 anni e oltre** (13–15, 16–17, 18+).
     Non scegliere fasce sotto i 13: la privacy dice che l'app non è
     rivolta ai minori di 13 anni, e sotto i 13 scattano le regole
     «Famiglie».
   - *Sicurezza dei dati:* vedi la tabella più sotto.
   - *Eliminazione dell'account:* https://astutetheapp.com/delete-account
   - *Servizi in primo piano* (foreground service): **nuovo dalla 1.0.3**,
     perché ora lezioni e libri si ascoltano anche a schermo spento. Vedi i
     testi qui sotto.
6. **Panoramica della pubblicazione → Invia modifiche per la revisione.**

### Servizi in primo piano: le risposte già scritte

Tipo: **Media playback** (Riproduzione di contenuti multimediali). Caso
d'uso: **Media playback**. Da incollare, in inglese:

- *A cosa serve*

  > When a reader presses play on a lesson or a book, Astute reads it aloud.
  > The voice goes on with the screen locked or another app open, with play,
  > pause and skip controls in the notification and on the lock screen. It
  > starts only when the reader presses play, and stops when they pause it or
  > close the player.

- *Cosa succede se viene rimandato o interrotto*

  > If it is deferred, the lesson does not start when the reader presses play.
  > If it is interrupted, the voice stops in the middle of a sentence while
  > the reader is walking or commuting with the phone in a pocket.

- *Video* (Google lo vuole, come link): venti secondi girati su un telefono
  Android. Apri una lezione, premi «Listen to this lesson», blocca lo schermo:
  si vede il lettore sulla schermata di blocco e si sente la voce che
  continua; premi pausa. Caricalo su YouTube come «Non in elenco» e incolla
  il link.

## App Store Connect

1. **App → Astute → Informazioni sull'app:** categoria principale
   **Istruzione** (*Education*), secondaria **Giochi → Quiz** (*Trivia*) o
   **Libri**. URL norme privacy: https://astutetheapp.com/privacy
2. **Versione (1.0) → lingua Inglese (U.S.)**:
   - *Nome* ← «App name» · *Sottotitolo* ← «Subtitle»
   - *Testo promozionale* ← «Promotional text»
   - *Descrizione* ← «Description»
   - *Parole chiave* ← «Keywords» (incolla così com'è, senza spazi)
   - *Novità di questa versione* ← «What's New» (alla prima versione
     Apple non lo chiede: tienilo per la 1.1)
   - *URL di supporto:* https://astutetheapp.com/support
   - *URL marketing:* https://astutetheapp.com
   - *Screenshot iPhone 6,9"* ← `app-store/en/iphone-6.9/`
   - *iPhone 6,5"* (se c'è il riquadro) ← `app-store/en/iphone-6.5/`
   - *iPad 13"* ← `app-store/en/ipad-13/`
3. **Aggiungi le lingue** (menu lingua in alto a destra): Italiano,
   Tedesco, Spagnolo (Spagna), Francese, Portoghese (Portogallo). Per ognuna
   gli stessi campi dalla sua sezione di `listing.md` e le immagini dalla sua
   cartella.
4. **Classificazione per età:** a tutto **Nessuno/No**, tranne
   *Informazioni mediche o terapeutiche* → **Rare/lievi** (ci sono carte di
   medicina). Contenuti generati dagli utenti: No. Accesso web libero: No.
   Se il questionario chiede di un assistente IA o chatbot: **Sì** (su
   Astute+ un assistente spiega le carte). Risultato atteso: 4+ o 9+.
5. **Privacy dell'app** (questionario «Raccolta dati»): rispondi come il
   file `ios/Runner/PrivacyInfo.xcprivacy`, che lo dice già:

| Dato | Raccolto | Legato all'utente | Tracciamento | Perché |
|---|---|---|---|---|
| ID utente, ID dispositivo | Sì | Sì | No | Funzionalità, analisi |
| Email, nome (solo con accesso Apple/Google) | Sì | Sì | No | Funzionalità |
| Interazioni con il prodotto | Sì | Sì | No | Funzionalità, personalizzazione, analisi |
| Altri contenuti dell'utente (note, segnalazioni) | Sì | Sì | No | Funzionalità |
| Cronologia acquisti | Sì | Sì | No | Funzionalità, analisi |
| Posizione approssimativa (solo se acconsenti) | Sì | Sì | No | Funzionalità, personalizzazione |
| Dati sugli arresti, prestazioni, diagnostica | Sì | Sì | No | Funzionalità, analisi |

   «Contatti» non va dichiarato: veniva dagli amici, tolti prima del
   lancio, e il file non lo elenca più (nessun codice aggiunge codici
   amico, e la rubrica del telefono non è mai letta).

6. **Abbonamenti:** Astute+ mensile e annuale «Pronti per l'invio» e
   allegati alla versione; l'offerta di 14 giorni gratis solo
   sull'annuale (la scheda la promette).
   Nomi, descrizioni e vantaggi dei due piani, nelle sei lingue, sono in
   `store/plans.md`.
7. **Informazioni per la revisione → Note:** incolla questo testo così
   com'è. Dice ad Apple le cose che non si vedono subito aprendo l'app: è
   una sua regola, e una funzione nascosta è un motivo per rifiutarla.

```
Astute is a reading app: five cards a day, paths, short lessons and books in summary, on twenty subjects. No account is needed to use any of it. Signing in with Apple or Google only backs up the reader's progress.

CONTENT FROM OUR SERVER. The cards, the lessons and some screens are HTML pages written by us and shown in WKWebView. They are the app's own content: things to read and small games on the same subjects. They cannot reach the network, ask for no permission, collect nothing and sell nothing. New ones are added in time, always of this kind. The app's wording, colours, sizes and the order of its sections are also read from our server.

ASTUTE+ is a monthly or yearly subscription, with 14 days free on the yearly plan, sold only through In-App Purchase. A new reader who does not subscribe is also given some days of Astute+ on the first day, with no purchase and nothing to cancel: they simply end.

NOT SWITCHED ON YET. An invitation (Profile): a reader sends a friend a link, and both get a free week of Astute+. Nothing is bought. It is in the app and turned off; we may turn it on later.

AI. With Astute+ an assistant (Anthropic's Claude) explains a card or answers a question about a news story. The app asks for consent before anything is sent, and says what is sent.
```

8. **Aggiungi per la revisione.**

## Google Play: Sicurezza dei dati

Stessi dati della tabella Apple, con questi nomi: *Informazioni personali*
(email, nome: facoltativi), *Posizione approssimativa* (facoltativa),
*Attività nelle app* (interazioni; altri contenuti generati dagli utenti),
*Informazioni finanziarie → Cronologia acquisti*, *Informazioni e
prestazioni app* (arresti anomali, diagnostica), *ID dispositivo o altri
ID*. Per tutti: **raccolti, non condivisi** (Firebase, RevenueCat,
PostHog, Anthropic ed ElevenLabs lavorano per conto nostro, e questo non è
«condivisione»), **criptati in transito**, **l'utente può chiederne
l'eliminazione**. Nessun dato venduto, nessuna pubblicità.

## Da decidere tu

- **iPad:** sull'iPad l'app è la colonna del telefono al centro dello
  schermo, con il nero ai lati: gli screenshot iPad mostrano proprio questo,
  com'è. Quanto è larga la colonna si cambia da remoto, senza una build
  (`column.width`, da 390 a 700). Se non vuoi presentarla così, prima del primo invio si può rendere
  l'app solo per iPhone (dopo non si torna indietro), oppure dare all'app
  un'impaginazione per tablet.
- **Le carte sono in inglese** in tutte le lingue: le schede lo dicono, e
  gli screenshot lo mostrano. Se preferisci, pubblica solo inglese e
  italiano finché le carte non sono tradotte.
- **Portoghese:** i testi sono in portoghese del Portogallo, come l'app.
  Per il Brasile (pt-BR) servirebbe una versione a parte.
- **Prova gratuita:** i testi promettono 14 giorni gratis sull'annuale.
  Controlla che l'offerta sia attiva in entrambi gli store.

## Rifare le immagini

Quando l'app cambia: `tool/store_shots.sh` rifà tutto (le carte disegnate,
l'app su ogni dispositivo e in ogni lingua, poi le didascalie). Le
didascalie si cambiano in `store/compose_shots.py`.
