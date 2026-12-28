# the face: dust on the skin, brighter where the light falls (shape: MediaPipe canonical face model, Apache 2.0)
import json
import numpy as np
V, Fc = [], []
for l in open('../mpw/mi/package/src/face-target/face-geometry/canonical-face-model.obj'):
    p = l.split()
    if not p: continue
    if p[0] == 'v': V.append([float(x) for x in p[1:4]])
    if p[0] == 'f': Fc.append([int(x.split('/')[0]) - 1 for x in p[1:4]])
V = np.array(V); Fc = np.array(Fc); print(V.shape, Fc.shape, V.min(0), V.max(0))
N = np.zeros_like(V); fn = np.cross(V[Fc[:, 1]] - V[Fc[:, 0]], V[Fc[:, 2]] - V[Fc[:, 0]])
for k in range(3): np.add.at(N, Fc[:, k], fn)
N /= np.linalg.norm(N, axis=1, keepdims=True)
if N[:, 2].mean() < 0: N = -N
r = np.random.default_rng(3); ar = np.linalg.norm(fn, axis=1); n = 95000
t = r.choice(len(Fc), n, p=ar / ar.sum()); u, v = r.random(n), r.random(n)
f = u + v > 1; u[f], v[f] = 1 - u[f], 1 - v[f]
mix = lambda A: A[Fc[t, 0]] * (1 - u - v)[:, None] + A[Fc[t, 1]] * u[:, None] + A[Fc[t, 2]] * v[:, None]
P = mix(V); Q = mix(N); Q /= np.linalg.norm(Q, axis=1, keepdims=True)
L = np.array([-.62, .55, .56]); L /= np.linalg.norm(L)
k = np.clip(Q @ L, 0, 1); rim = np.clip(Q @ np.array([.93, .1, -.1]), 0, 1) ** 2
I = .03 + 1.25 * k ** 1.7 + .12 * rim
e = np.sqrt((P[:, 0] / 7.9) ** 2 + ((P[:, 1] - .2) / 8.9) ** 2); h = np.clip((e - .64) / .4, 0, 1); I *= (1 - h * h * (3 - 2 * h)) ** 1.3 * .97 + .03
# towards the edge the skin comes loose and is dust
keep = r.random(n) > h * .75; P += r.normal(size=P.shape) * (h ** 2)[:, None] * [.9, 1, .9]
json.dump([[round(float(x), 3) for x in (*p, i)] for p, i, q in zip(P, I, keep) if q], open('face.json', 'w'), separators=(',', ':'))
