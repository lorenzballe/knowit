# Venti carte al giorno

Ogni notte si disegnano venti carte nuove. La mattina il titolare le prova con
il dito e dà a ciascuna un voto da 1 a 10. Il voto decide:

| voto | che cosa succede |
|---|---|
| 8, 9, 10 | la carta diventa vera ed entra nell'app, da sola |
| 6, 7 | si rifà, con quello che non andava, e torna il giorno dopo |
| da 1 a 5 | si butta, e si scrive il perché |

Nessuna carta entra nell'app senza un voto.

## Un giorno

```
docs/cards/venti/2026-12-29/
  elenco.json     le venti carte: id, nome, che cosa racconta, il gesto
  FATTI.md        un capitolo per carta, titolo = id: ogni cosa vera e dove si legge
  carte/<id>.js   il disegno e il gesto (il telaio comune è due.js e due.css)
  VOTI.md         i voti dati, copiati qui la notte dopo
```

`pagine/` e `pub/` si rifanno da sole e non vanno in git.

## Gli strumenti

| comando | che cosa fa |
|---|---|
| `python3 tool/cards/venti/pagina.py <giorno> [id…]` | monta le pagine delle carte |
| `node tool/cards/venti/scatta.cjs <giorno> <id> foto.png 366x606 3 0,1,2` | fotografa una carta; `CALM=1` con il movimento spento |
| `python3 tool/cards/venti/controlla.py <giorno>` | lunghezze, figure, fatti, id nuovi, varietà |
| `python3 tool/cards/venti/pubblica.py <giorno> [--detto "…"]` | la pagina da votare, in `pub/index.html` |
| `node tool/cards/venti/prova.cjs <giorno> [cartella]` | la prova come da un telefono: carte, voti, motivi |
| `python3 tool/cards/venti/taglia.py` | ritaglia una figura nuova per `sagome.json` |

Le figure già pronte, da dove vengono e chi le ha fatte: `FIGURE.md`.
Le idee ancora da disegnare: `idee.json`, prima quelle delle materie che hanno
meno carte.

Tutto il giro, passo per passo, sta nella skill `astute-venti`
(`.claude/skills/astute-venti/SKILL.md`).
