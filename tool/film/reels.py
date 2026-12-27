"""Fetches the real films of the opening and cuts them to the shape of a phone.

    python reels.py <work folder>      writes <work folder>/r/<id>/001.jpg ... 150.jpg

All from mixkit.co, and only films whose own page carried the "Free License"
when checked on 27 December 2026. Films marked "Restricted License" cannot be
used in an advert: check the page before adding one.
"""
import os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

IDS = '''22732 1479 1548 1545 41859 44007 10434 10428 1168 51500 1191 51757 51283 830
4188 4127 4157 1778 372 4103 5111 50800 5107 4067 63 677 4035 10429 371 2168 50433
4447 41108 4064 10419 44001'''.split()


def one(i, out):
    src = f'{out}/v/{i}.mp4'
    if not os.path.exists(src):
        subprocess.run(['curl', '-fsS', '-m', '120', '-o', src, f'https://assets.mixkit.co/videos/{i}/{i}-1080.mp4'], check=True)
    os.makedirs(f'{out}/r/{i}', exist_ok=True)
    long = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', src],
                                capture_output=True, text=True, check=True).stdout)
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-ss', str(min(1, max(0, long - 6))), '-t', '5', '-i', src, '-vf',
                    "fps=30,crop='min(iw,ih*9/16)':ih,scale=576:1024:flags=lanczos,eq=saturation=1.22:contrast=1.05",
                    '-q:v', '3', f'{out}/r/{i}/%03d.jpg'], check=True)
    n = len(os.listdir(f'{out}/r/{i}'))
    assert n == 150, f'{i}: {n} frames'


if __name__ == '__main__':
    out = sys.argv[1]
    os.makedirs(f'{out}/v', exist_ok=True)
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda i: one(i, out), IDS))
