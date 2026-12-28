"""Sets the app's screens for Google Play and the App Store: each screen
floating on the night paper in a pane of frosted glass, under its caption,
at the exact size each store asks for each device.

    tool/store_shots.sh            # photographs every device, every language
    python3 store/compose_shots.py RAW [lang ...]

RAW is the folder tool/store_shots.dart wrote into, as RAW/<lang>/<device>/
shot-<name>.png. This writes:

    store/google-play/<lang>/phone/       1080 x 1920   (9:16)
    store/google-play/<lang>/tablet-7/    1080 x 1920   (9:16, a 7-inch tablet's layout)
    store/google-play/<lang>/tablet-10/   1440 x 2560   (9:16, a 10-inch tablet's layout)
    store/google-play/<lang>/feature-graphic.png   1024 x 500
    store/google-play/icon-512.png        512 x 512
    store/app-store/<lang>/iphone-6.9/    1320 x 2868
    store/app-store/<lang>/iphone-6.5/    1242 x 2688
    store/app-store/<lang>/ipad-13/       2064 x 2752

as JPEG (both stores take it; no transparency, a fraction of a PNG's
weight), numbered in the order the stores show them.

The look is the app's own: Fraunces for the caption, Figtree under it, the
night paper, and the screen set in a pane of glass with the colour of what
it shows glowing behind it. No outline anywhere, no drawn phone. A screen
is the app as that device lays it out, with the device's own status bar
and home bar, never a phone's picture stretched.

The captions are written by hand in each language below: a few words
that say what the screen is for, and a quieter line under them. They never
say anything the screen does not show, never a price and never a call to
press anything, which the stores' rules forbid on screenshots.
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONTS = ROOT / "assets" / "fonts"
HERE = Path(__file__).resolve().parent
ICON = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png"

NIGHT = (11, 11, 13)
CREAM = (244, 242, 236)
QUIET = (160, 157, 150)

# Each store's folder, the device the camera held, and the picture's size.
TARGETS = [
    ("google-play", "phone", "android", (1080, 1920)),
    ("google-play", "tablet-7", "tab7", (1080, 1920)),
    ("google-play", "tablet-10", "tab10", (1440, 2560)),
    ("app-store", "iphone-6.9", "iphone69", (1320, 2868)),
    ("app-store", "iphone-6.5", "iphone65", (1242, 2688)),
    ("app-store", "ipad-13", "ipad13", (2064, 2752)),
]

# The story, in the order the stores show it: what Astute is, the card you
# play, the path that says where it leads (the first three are all a search
# shows), the question no other quiz asks, the why, the books and courses,
# the day's challenge, and who you become.
ORDER = ["today", "drawn", "path", "sure", "answer", "learn", "explore", "journey"]

CAPTIONS = {
    "en": {
        "today": ("Five cards a day. A little sharper.", "Real questions, from the subjects you choose."),
        "drawn": ("Cards you play, not just read.", "Tap, drag, and watch the answer happen."),
        "path": ("A path for every subject.", "Short steps, in order. The first is free."),
        "sure": ("How sure are you?", "Say it before you see the answer."),
        "answer": ("Then see why.", "The answer, the trap and the source."),
        "explore": ("Today’s challenge, the same for everyone.", "Five questions, up to 500 points."),
        "learn": ("Big books. Short courses.", "Read or listen, a few minutes at a time."),
        "journey": ("Watch yourself get sharper.", "Your score and your skills, week by week, with Astute+."),
    },
    "it": {
        "today": ("Cinque carte al giorno. Un po’ più svegli.", "Domande vere, dalle materie che scegli tu."),
        "drawn": ("Carte da giocare, non solo da leggere.", "Tocchi, trascini, e la risposta prende forma."),
        "path": ("Un percorso per ogni materia.", "Tappe brevi, in ordine. La prima è gratis."),
        "sure": ("Quanto sei sicuro?", "Dillo prima di vedere la risposta."),
        "answer": ("Poi scopri il perché.", "La risposta, la trappola e la fonte."),
        "explore": ("La sfida di oggi, uguale per tutti.", "Cinque domande, fino a 500 punti."),
        "learn": ("Grandi libri. Corsi brevi.", "Da leggere o ascoltare, pochi minuti alla volta."),
        "journey": ("Guarda quanto migliori.", "Il punteggio e le tue abilità, settimana per settimana, con Astute+."),
    },
    "de": {
        "today": ("Fünf Karten am Tag. Ein bisschen klüger.", "Echte Fragen aus den Fächern, die du wählst."),
        "drawn": ("Karten zum Spielen, nicht nur zum Lesen.", "Tippen, ziehen und die Antwort entstehen sehen."),
        "path": ("Ein Weg für jedes Fach.", "Kurze Schritte, der Reihe nach. Der erste ist gratis."),
        "sure": ("Wie sicher bist du?", "Sag es, bevor du die Antwort siehst."),
        "answer": ("Dann erfährst du, warum.", "Die Antwort, die Falle und die Quelle."),
        "explore": ("Die Herausforderung des Tages, für alle gleich.", "Fünf Fragen, bis zu 500 Punkte."),
        "learn": ("Große Bücher. Kurze Kurse.", "Zum Lesen oder Hören, immer nur ein paar Minuten."),
        "journey": ("Sieh, wie du schärfer wirst.", "Deine Punktzahl und deine Fähigkeiten, Woche für Woche, mit Astute+."),
    },
    "es": {
        "today": ("Cinco cartas al día. Un poco más listo.", "Preguntas de verdad, de los temas que eliges."),
        "drawn": ("Cartas para jugar, no solo para leer.", "Toca, arrastra y mira cómo ocurre la respuesta."),
        "path": ("Un camino para cada tema.", "Pasos cortos, en orden. El primero es gratis."),
        "sure": ("¿Cómo de seguro estás?", "Dilo antes de ver la respuesta."),
        "answer": ("Y luego, el porqué.", "La respuesta, la trampa y la fuente."),
        "explore": ("El reto de hoy, igual para todos.", "Cinco preguntas, hasta 500 puntos."),
        "learn": ("Grandes libros. Cursos cortos.", "Para leer o escuchar, en pocos minutos."),
        "journey": ("Mira cómo te vuelves más agudo.", "Tu puntuación y tus habilidades, semana a semana, con Astute+."),
    },
    "fr": {
        "today": ("Cinq cartes par jour. Un peu plus vif.", "De vraies questions, dans les sujets que tu choisis."),
        "drawn": ("Des cartes à jouer, pas seulement à lire.", "Touche, fais glisser, et regarde la réponse arriver."),
        "path": ("Un chemin pour chaque sujet.", "De petites étapes, dans l’ordre. La première est gratuite."),
        "sure": ("À quel point es-tu sûr ?", "Dis-le avant de voir la réponse."),
        "answer": ("Puis découvre pourquoi.", "La réponse, le piège et la source."),
        "explore": ("Le défi du jour, le même pour tous.", "Cinq questions, jusqu’à 500 points."),
        "learn": ("De grands livres. Des cours courts.", "À lire ou à écouter, quelques minutes à la fois."),
        "journey": ("Regarde-toi progresser.", "Ton score et tes compétences, semaine après semaine, avec Astute+."),
    },
    "pt": {
        "today": ("Cinco cartas por dia. Um pouco mais esperto.", "Perguntas a sério, dos temas que escolhes."),
        "drawn": ("Cartas para jogar, não só para ler.", "Toca, arrasta e vê a resposta acontecer."),
        "path": ("Um caminho para cada tema.", "Passos curtos, por ordem. O primeiro é grátis."),
        "sure": ("Quão seguro estás?", "Diz antes de veres a resposta."),
        "answer": ("Depois, descobre porquê.", "A resposta, a armadilha e a fonte."),
        "explore": ("O desafio de hoje, igual para todos.", "Cinco perguntas, até 500 pontos."),
        "learn": ("Grandes livros. Cursos curtos.", "Para ler ou ouvir, poucos minutos de cada vez."),
        "journey": ("Vê-te ficar mais afiado.", "A tua pontuação e as tuas competências, semana a semana, com Astute+."),
    },
}

# The feature graphic's line, the app's own promise.
FEATURE = {
    "en": "Five cards a day.\nA little sharper.",
    "it": "Cinque carte al giorno.\nUn po’ più svegli.",
    "de": "Fünf Karten am Tag.\nEin bisschen klüger.",
    "es": "Cinco cartas al día.\nUn poco más listo.",
    "fr": "Cinq cartes par jour.\nUn peu plus vif.",
    "pt": "Cinco cartas por dia.\nUm pouco mais esperto.",
}

SS = 3  # masks drawn three times over and brought down, for smooth corners


def fraunces(size: int, weight: int = 560) -> ImageFont.FreeTypeFont:
    font = ImageFont.truetype(str(FONTS / "Fraunces.ttf"), size)
    font.set_variation_by_axes([min(144, size), weight, 0, 0])
    return font


def figtree(size: int, weight: int = 500) -> ImageFont.FreeTypeFont:
    font = ImageFont.truetype(str(FONTS / "Figtree.ttf"), size)
    font.set_variation_by_axes([weight])
    return font


def rounded_mask(size: tuple[int, int], radius: float) -> Image.Image:
    w, h = size
    big = Image.new("L", (w * SS, h * SS), 0)
    ImageDraw.Draw(big).rounded_rectangle([0, 0, w * SS - 1, h * SS - 1], radius=radius * SS, fill=255)
    return big.resize(size, Image.LANCZOS)


def lines_for(text: str, font: ImageFont.FreeTypeFont, width: int, most: int) -> list[str] | None:
    """[text] broken into at most [most] lines no wider than [width], the
    break chosen so the lines are as even as can be (a sentence's end
    preferred); None when it does not fit."""
    words = text.split()
    best, best_score = None, None

    def split(ws: list[str], n: int):
        if n == 1:
            yield [" ".join(ws)]
            return
        for i in range(1, len(ws)):
            for rest in split(ws[i:], n - 1):
                yield [" ".join(ws[:i])] + rest

    for n in range(1, most + 1):
        if n > len(words):
            break
        for cand in split(words, n):
            widths = [font.getlength(c) for c in cand]
            if max(widths) > width:
                continue
            score = max(widths) - min(widths) * 0.5
            # A break after a full stop or comma reads best. Both weights are
            # in letters' heights, so a big picture breaks as a small one.
            score -= sum(font.size * 4 for c in cand[:-1] if c.endswith((".", ",", "?")))
            # A line of one short word is a widow.
            score += sum(font.size * 6 for c in cand if len(c.split()) == 1 and len(c) < 8)
            if best_score is None or score < best_score:
                best, best_score = cand, score
        if best:
            return best
    return None


def accent(screen: Image.Image) -> tuple[int, int, int]:
    """The colour the screen is most of, among its strong colours: what
    glows behind it."""
    small = screen.convert("RGB").resize((60, 120))
    hsv = small.convert("HSV")
    picks = [rgb for rgb, (h, s, v) in zip(small.get_flattened_data(), hsv.get_flattened_data()) if s > 110 and v > 120]
    if len(picks) < 40:
        return (120, 110, 190)
    r = sum(p[0] for p in picks) // len(picks)
    g = sum(p[1] for p in picks) // len(picks)
    b = sum(p[2] for p in picks) // len(picks)
    return (r, g, b)


def compose(screen: Image.Image, title: str, under: str, size: tuple[int, int], tablet: bool) -> Image.Image:
    W, H = size
    u = W / 1080  # the unit: the phone picture's pixel
    canvas = Image.new("RGB", (W, H), NIGHT)
    margin = round(70 * u) if not tablet else round(W * 0.08)
    text_w = W - 2 * margin

    # The caption, as large as fits in two lines (three on a narrow one).
    size_h = round(86 * u * (0.92 if tablet else 1))
    while True:
        head = fraunces(size_h, 560)
        lines = lines_for(title, head, text_w, 2) or (lines_for(title, head, text_w, 3) if size_h < 70 * u else None)
        if lines:
            break
        size_h -= 2
    sub_size = round(36 * u * (0.92 if tablet else 1))
    while True:
        sub = figtree(sub_size, 500)
        # One line where it fits at a little smaller; else two.
        sub_lines = lines_for(under, sub, text_w, 1 if sub_size > 31 * u * (0.92 if tablet else 1) else 2)
        if sub_lines:
            break
        sub_size -= 1
    top = round(H * 0.052)
    lead = round(size_h * 1.08)
    sub_lead = round(sub_size * 1.36)
    gap = round(size_h * 0.34)
    text_h = lead * len(lines) + gap + sub_lead * len(sub_lines)
    # Room for two lines of caption and one under them on every picture,
    # so the screens are the same size from one to the next as they are
    # swiped; a shorter caption sits in the middle of that room.
    room = max(text_h, lead * 2 + gap + sub_lead)
    top += (room - text_h) // 2
    text_bottom = round(H * 0.052) + room

    # The screen: as large as the room under the caption allows.
    room_top = text_bottom + round(54 * u)
    foot = round(H * 0.035)
    scale = min((H - room_top - foot) / screen.height, (W - 2 * round(40 * u)) / screen.width)
    sw, sh = round(screen.width * scale), round(screen.height * scale)
    sx, sy = (W - sw) // 2, H - foot - sh
    # A phone's screen has its corners; a tablet's are tighter.
    radius = sw * (0.028 if tablet else 0.105)
    glass = round(sw * (0.014 if tablet else 0.026))

    # The glow: the screen's own colour, soft, behind it.
    tint = accent(screen)
    glow = Image.new("RGB", (W, H), NIGHT)
    gd = ImageDraw.Draw(glow)
    cx, cy = W / 2, sy + sh * 0.42
    rx, ry = sw * 0.62, sh * 0.42
    gd.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=tuple(int(NIGHT[i] + (tint[i] - NIGHT[i]) * 0.55) for i in range(3)))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=W * 0.13))
    canvas = glow

    # The shadow under the pane, so it floats.
    shadow = Image.new("L", (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        [sx - glass, sy - glass + round(30 * u), sx + sw + glass, sy + sh + glass + round(30 * u)],
        radius=radius + glass, fill=170)
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=round(46 * u)))
    canvas.paste(Image.new("RGB", (W, H), (0, 0, 0)), (0, 0), shadow)

    # The pane of glass: the glow seen through frost, a sheen across its
    # top, no line round it.
    pw, ph = sw + 2 * glass, sh + 2 * glass
    px, py = sx - glass, sy - glass
    behind = canvas.crop((px, py, px + pw, py + ph)).filter(ImageFilter.GaussianBlur(radius=round(18 * u)))
    frost = Image.new("RGB", (pw, ph), (255, 255, 255))
    pane = Image.blend(behind, frost, 0.10)
    sheen = Image.new("L", (pw, ph), 0)
    sd = ImageDraw.Draw(sheen)
    for y in range(ph):
        t = y / ph
        sd.line([(0, y), (pw, y)], fill=int(max(0, 0.16 - t * 0.5) * 255))
    pane = Image.composite(Image.new("RGB", (pw, ph), (255, 255, 255)), pane, sheen)
    canvas.paste(pane, (px, py), rounded_mask((pw, ph), radius + glass))

    # The screen in it.
    shown = screen.convert("RGB").resize((sw, sh), Image.LANCZOS)
    canvas.paste(shown, (sx, sy), rounded_mask((sw, sh), radius))

    # The caption over it all.
    d = ImageDraw.Draw(canvas)
    for i, line in enumerate(lines):
        d.text((W / 2, top + i * lead), line, font=head, fill=CREAM, anchor="ma")
    y = top + lead * len(lines) + gap
    for i, line in enumerate(sub_lines):
        d.text((W / 2, y + i * sub_lead), line, font=sub, fill=QUIET, anchor="ma")
    return canvas


def card_face(path: Path, height: int) -> Image.Image:
    face = Image.open(path).convert("RGB")
    w = round(face.width * height / face.height)
    face = face.resize((w, height), Image.LANCZOS)
    out = Image.new("RGBA", (w, height), (0, 0, 0, 0))
    out.paste(face, (0, 0), rounded_mask((w, height), w * 0.09))
    return out


def feature_graphic(lang: str, faces: Path) -> Image.Image:
    """Google Play's 1024 by 500: the promise on the left, three of the
    day's cards fanned on the right, the icon over the line."""
    W, H = 1024, 500
    big = Image.new("RGB", (W, H), NIGHT)
    gd = ImageDraw.Draw(big)
    gd.ellipse([560, -40, 1120, 560], fill=(46, 60, 52))
    big = big.filter(ImageFilter.GaussianBlur(radius=110))
    cards = [
        ("art-turn-the-ambassadors-medium-end.png", -9, 672, 70),
        ("history-caesar-cipher-wheel-medium-start.png", 7, 884, 60),
        ("food-cut-the-farmland-medium-start.png", -1, 774, 40),
    ]
    for name, angle, x, y in cards:
        face = card_face(faces / name, 430)
        sh = Image.new("RGBA", (face.width + 80, face.height + 80), (0, 0, 0, 0))
        sh.paste(Image.new("RGBA", face.size, (0, 0, 0, 150)), (40, 52), face.split()[3])
        sh = sh.filter(ImageFilter.GaussianBlur(18))
        face_pad = Image.new("RGBA", sh.size, (0, 0, 0, 0))
        face_pad.paste(face, (40, 40), face)
        layer = Image.alpha_composite(sh, face_pad).rotate(angle, resample=Image.BICUBIC, expand=True)
        big.paste(layer, (x - layer.width // 2 + 40, y - 40), layer)
    # The words' side, darkened so they read over a card's edge.
    fade = Image.new("L", (W, H), 0)
    fd = ImageDraw.Draw(fade)
    for x in range(W):
        fd.line([(x, 0), (x, H)], fill=int(255 * max(0, min(1, (620 - x) / 90))))
    big.paste(Image.new("RGB", (W, H), NIGHT), (0, 0), fade.point(lambda v: int(v * 0.92)))
    icon = Image.open(ICON).convert("RGB").resize((76, 76), Image.LANCZOS)
    big.paste(icon, (64, 84), rounded_mask((76, 76), 17))
    d = ImageDraw.Draw(big)
    d.text((160, 121), "Astute", font=fraunces(42, 520), fill=CREAM, anchor="lm")
    size = 56
    lines = FEATURE[lang].split("\n")
    while max(fraunces(size).getlength(l) for l in lines) > 470:
        size -= 2
    head = fraunces(size, 560)
    for i, line in enumerate(lines):
        d.text((64, 212 + i * round(size * 1.12)), line, font=head, fill=CREAM)
    return big


def save(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(path, "JPEG", quality=90, subsampling=0, optimize=True, progressive=False)


def main(argv: list[str]) -> int:
    if not argv:
        print(__doc__, file=sys.stderr)
        return 2
    raw = Path(argv[0])
    langs = argv[1:] or list(CAPTIONS)
    missing = 0
    icon = Image.open(ICON).convert("RGB").resize((512, 512), Image.LANCZOS)
    (HERE / "google-play").mkdir(exist_ok=True)
    icon.save(HERE / "google-play" / "icon-512.png", "PNG", optimize=True)
    for lang in langs:
        for store, folder, device, size in TARGETS:
            tablet = device in ("tab7", "tab10", "ipad13")
            for n, name in enumerate(ORDER, 1):
                src = raw / lang / device / f"shot-{name}.png"
                if not src.exists():
                    print(f"missing {src}", file=sys.stderr)
                    missing += 1
                    continue
                title, under = CAPTIONS[lang][name]
                pic = compose(Image.open(src), title, under, size, tablet)
                assert pic.size == size, (pic.size, size)
                save(pic, HERE / store / lang / folder / f"{n:02d}-{name}.jpg")
            # The folder is loaded whole: nothing of an older story stays in it.
            kept = {f"{n:02d}-{name}.jpg" for n, name in enumerate(ORDER, 1)}
            for old in (HERE / store / lang / folder).glob("[0-9][0-9]-*.jpg"):
                if old.name not in kept:
                    old.unlink()
        faces = raw.parent / "faces" / lang / "android"
        if faces.exists():
            save(feature_graphic(lang, faces), HERE / "google-play" / lang / "feature-graphic.jpg")
        print(f"{lang}: done")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
