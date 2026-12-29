# App icon

`source/master-light.png` and `source/master-dark.png` are the artwork, as
supplied: 1024px, square, full bleed. Nothing here redraws them — `sizes.py`
only resizes, so what ships on a phone is the drawing itself.

```sh
python3 tool/icons/sizes.py
```

`source/supplied-*.png` are the other exports that came with the masters. They
are kept for reference and nothing reads them; the two masters are enough to
produce every size.

The source files live here rather than in `assets/` because `pubspec.yaml`
bundles everything under `assets/brand/`, and shipping five 1024px copies
inside the app to show one 26px mark is weight for nothing.

Three platform rules the script handles, each of which is otherwise found out
at submission time:

- **iOS ships square and opaque.** The system rounds the corners itself, and
  App Store Connect rejects an icon with an alpha channel, so those files are
  flattened onto the ground the artwork already sits on. The 1024 is
  byte-for-byte the supplied master.
- **Android and the web round their own corners** — 20%, matching the rounded
  exports that came with the masters.
- **A maskable icon gets cropped** to whatever shape the launcher uses, so the
  artwork shrinks to 80% and the ground runs full bleed.

The in-app mark follows the theme: `assets/brand/mark-*.png` ship in both and
`BrandMark` picks, while the web favicon swaps on `prefers-color-scheme`.

## Ventaglio 20

The icon is now the logo's A alone, cream on near-black (`A_ALONE` in
`fan20.py`; the fan of twenty cards stays in its layers, off). Since
28 December 2026 the ground is lit from above, and since the 29th it is the
one iOS draws behind the icons beside ours in dark mode (the Calculator, the
Phone, Wiser), measured on a phone: `LIT` (33, 33, 33) at the top edge falling
evenly to `SHADE` (13, 13, 13) at the bottom, with a fixed grain so the few
greys between them never show as stripes. The Icon Composer file says 31 to 15
(`FILE_LIT`, `FILE_SHADE`), because iOS pushes each end of a gradient out by
about an eighth of the way between them; Apple's ground by its name
(`"system-dark"`) is not used, as Icon Composer draws it lighter. The A has not
moved. `sizes.py` also
cuts the public site's icons (site/favicon.png, apple-touch-icon.png,
icon.png, assets/icon.webp) and the paywall's success-icon.png.
Its layers are in `source/fan20-*.png` (the cards, the A, and the A with its
inside filled, where the cards never show). Build everything from them, then
cut the flat sizes:

```sh
python3 tool/icons/fan20.py && python3 tool/icons/sizes.py
```

`fan20.py` writes the two masters (cream ground and near-black ground), the
iOS dark and tinted 1024s, and:

- `ios/Runner/AppIcon.icon`: the Icon Composer file. iOS 26 draws it as Liquid
  Glass, with the A in front of the cards, each with its own light and shadow,
  on a cream ground in light mode and near-black in dark mode; iOS makes the
  clear and tinted looks from the same layers. Xcode uses it instead of the
  asset catalogue's `AppIcon`, which stays with its light, dark and tinted
  entries for older iOS.
- Android's adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml`): the mark over
  the same lit ground (`drawable/ic_launcher_background.xml`, a vector, its
  light counted from the 72 points a launcher shows), sized into the safe
  circle, plus the monochrome layer that Android 13 and later tint with the
  phone's theme.

To see it as iOS draws it, without a phone: Actions, *iOS build check*, Run
workflow, `only: icon`. A Mac compiles the Icon Composer file and draws it in
the light, dark, tinted and clear looks; `greys.py` says the greys of the
ground in the log.
