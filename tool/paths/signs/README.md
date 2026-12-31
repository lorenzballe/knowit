# The signs of the paths

What each path, and each chapter that has its own, goes by: **one thing, lit from
above**. The app's own A is lit like that, and that light is all the signs have in
common: each is a different thing, made in a different way. Economics is a trolley all
wire, history a carved column, science a flask cut like a stone, nature a fern still
rolled up, culture an amphora with a line going round it.

The pictures have no colour, only light. The app gives them the colour of their path,
or the shade of the chapter, by day and by night (`lib/paths/sign.dart`), so one picture
does for every place it stands in: the chapter's page, the path's card, Your paths,
Every path. The pictures of the steps that are told (`remote/steps.json`, `picture`) are
made here too, with the same light.

- `signs.py`: a sign each, by the path's name (`history`, `skill.focus`) or the
  chapter's (`economics/money`).
- `steps.py`: a picture each for the told steps (`steps/shop-cameras`).
- `shapes.py`: the flat outlines they start from.
- `render.py`: the stage, the lights, and what a thing can be made of (a slab, a tube, a
  thread, a thing turned on a wheel, a wire net, a skin that is blown up).
- `make.py`: cuts what came out, evens the light, names it by its bytes, puts it on the
  site and tells `remote/paths.json`.
- `put.py`: gives a chapter a sign that is already there, or takes one away.

## Making one

```
pip install --target <bpy> bpy; pip install --target <geo> shapely numpy
SM=14 SIZE=480 PYTHONPATH=<bpy>:<geo> python3 tool/paths/signs/render.py /tmp/seen economics/money
PYTHONPATH=<bpy>:<geo> python3 tool/paths/signs/render.py /tmp/signs economics/money
python3 tool/paths/signs/make.py /tmp/signs
python3 tool/remote/check.py && python3 tool/remote/bundle.py
```

The first is quick, to look at; the second is the one that goes out. Then see it where
it stands, by day and by night:
`OUT=/tmp/seen WHO=economics ONLY=chapter STATE=mid flutter test tool/path_shots.dart --update-goldens`.

No build is needed for a new sign, a changed one or one moved: phones take it with the
remote document. Any other picture does as well, a photo or a drawing, if it is only
light on nothing (white where it is lit, clear where there is nothing).

## What a sign must keep

- **One thing, with a name.** Whoever sees it says what it is in a word. A scene, a
  symbol of a symbol, or letters are no sign.
- **Never two made in the same way.** Carved, woven, wire, blown up, folded, liquid,
  grain by grain, turned on a wheel. Nothing cut in slices: the owner turned that down on
  31 December 2026, on nine of them.
- It holds at the size of a thumb and at the width of a phone. Thin things vanish small,
  and fine grain turns to dirt in the pale colours.
- It is lit from above and goes dark at its foot, where the title starts. It is seen
  from a little to one side, never flat from the front.
- It fills its picture to the edges: `make.py` cuts what is empty.
- Look at it in yellow by day before anything else: it is the colour that forgives least.
