#!/usr/bin/env python3
"""Post videos to the owner's TikTok account (@astutetheapp) through the
Content Posting API v2. Run from .github/workflows/tiktok.yml.

  tiktok.py authorize-url [--state S]
  tiktok.py connect <code>
  tiktok.py post <video.mp4> --caption TEXT --mode draft|direct [--privacy SELF_ONLY]

Env: TIKTOK_CLIENT_KEY, TIKTOK_CLIENT_SECRET (connect/post) and
GOOGLE_APPLICATION_CREDENTIALS (Firebase admin key; tokens live in the
admin-only Firestore doc ops/tiktok). Tokens are never printed.
"""
import argparse, json, os, secrets, sys, time, urllib.error, urllib.parse, urllib.request

API = "https://open.tiktokapis.com"
AUTHORIZE = "https://www.tiktok.com/v2/auth/authorize/"
REDIRECT_URI = "https://astutetheapp.com/tiktok/callback/"
SCOPES = "user.info.basic,video.upload,video.publish"
DOC = ("ops", "tiktok")
MB = 1024 * 1024
MIN_CHUNK, MAX_CHUNK, STD_CHUNK = 5 * MB, 64 * MB, 10 * MB


def authorize_url(client_key, state):
    q = urllib.parse.urlencode({"client_key": client_key, "scope": SCOPES,
                                "response_type": "code", "redirect_uri": REDIRECT_URI, "state": state})
    return f"{AUTHORIZE}?{q}"


def chunk_plan(size):
    """(chunk_size, total_chunk_count) per the media transfer guide: files
    up to 64 MB go whole; bigger ones in 10 MB chunks, the last absorbing the
    remainder (count = floor(size / chunk))."""
    if size <= 0:
        raise ValueError("empty video")
    if size <= MAX_CHUNK:
        return size, 1
    count = size // STD_CHUNK
    if count > 1000:
        raise ValueError("video too large")
    return STD_CHUNK, count


def chunk_ranges(size, chunk, count):
    """Inclusive (first, last) byte ranges; the last chunk takes the rest."""
    out = []
    for i in range(count):
        first = i * chunk
        last = size - 1 if i == count - 1 else first + chunk - 1
        out.append((first, last))
    return out


def env(name):
    v = os.environ.get(name)
    if not v:
        sys.exit(f"{name} is not set")
    return v


def http(method, url, data=None, headers=None):
    req = urllib.request.Request(url, data=data, method=method, headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def token_request(params):
    body = urllib.parse.urlencode(params).encode()
    status, raw = http("POST", f"{API}/v2/oauth/token/", body,
                       {"Content-Type": "application/x-www-form-urlencoded"})
    data = json.loads(raw or b"{}")
    if status != 200 or "access_token" not in data:
        # error / error_description only; never echo the body wholesale.
        sys.exit(f"token request failed ({status}): {data.get('error')} {data.get('error_description')}")
    if os.environ.get("GITHUB_ACTIONS"):
        for k in ("access_token", "refresh_token"):
            print(f"::add-mask::{data[k]}")
    return data


def api(path, token, body=None):
    status, raw = http("POST", f"{API}{path}", json.dumps(body or {}).encode(),
                       {"Authorization": f"Bearer {token}", "Content-Type": "application/json; charset=UTF-8"})
    data = json.loads(raw or b"{}")
    err = data.get("error", {})
    if status != 200 or err.get("code") != "ok":
        sys.exit(f"{path} failed ({status}): {err.get('code')} {err.get('message')} logid={err.get('log_id') or err.get('logid')}")
    return data.get("data", {})


def doc():
    import firebase_admin
    from firebase_admin import firestore
    if not firebase_admin._apps:
        firebase_admin.initialize_app()
    return firestore.client().collection(DOC[0]).document(DOC[1])


def save(ref, t):
    now = int(time.time())
    ref.set({"refresh_token": t["refresh_token"], "open_id": t.get("open_id"), "scope": t.get("scope"),
             "refresh_expires_at": now + int(t.get("refresh_expires_in", 0)), "updated_at": now}, merge=True)


def cmd_connect(code):
    t = token_request({"client_key": env("TIKTOK_CLIENT_KEY"), "client_secret": env("TIKTOK_CLIENT_SECRET"),
                       "code": urllib.parse.unquote(code.strip()), "grant_type": "authorization_code",
                       "redirect_uri": REDIRECT_URI})
    save(doc(), t)
    print(f"connected open_id={t.get('open_id')} scope={t.get('scope')}")


def access_token():
    ref = doc()
    snap = ref.get()
    if not snap.exists or not snap.get("refresh_token"):
        sys.exit("not connected: run the connect action first")
    t = token_request({"client_key": env("TIKTOK_CLIENT_KEY"), "client_secret": env("TIKTOK_CLIENT_SECRET"),
                       "grant_type": "refresh_token", "refresh_token": snap.get("refresh_token")})
    save(ref, t)  # refresh tokens rotate; the old one is now dead
    return t["access_token"]


def fetch_video(src):
    if src.startswith("https://"):
        path = os.path.join(os.environ.get("RUNNER_TEMP", "/tmp"), "tiktok_video.mp4")
        urllib.request.urlretrieve(src, path)
        return path
    if not os.path.isfile(src):
        sys.exit(f"no such video: {src}")
    return src


def upload(url, path, size, chunk, count):
    with open(path, "rb") as f:
        for i, (first, last) in enumerate(chunk_ranges(size, chunk, count)):
            f.seek(first)
            part = f.read(last - first + 1)
            for attempt in range(3):
                status, _ = http("PUT", url, part, {"Content-Type": "video/mp4", "Content-Length": str(len(part)),
                                                    "Content-Range": f"bytes {first}-{last}/{size}"})
                if status < 500:
                    break
                time.sleep(2 ** attempt)
            if status not in (200, 201, 206):
                sys.exit(f"chunk {i + 1}/{count} upload failed ({status})")
            print(f"chunk {i + 1}/{count} -> {status}")


def cmd_post(src, caption, mode, privacy):
    path = fetch_video(src)
    size = os.path.getsize(path)
    chunk, count = chunk_plan(size)
    source = {"source": "FILE_UPLOAD", "video_size": size, "chunk_size": chunk, "total_chunk_count": count}
    token = access_token()
    if mode == "direct":
        info = api("/v2/post/publish/creator_info/query/", token)
        options = info.get("privacy_level_options") or []
        print(f"creator @{info.get('creator_username')} privacy options: {options}")
        if privacy not in options:
            sys.exit(f"privacy {privacy} not allowed; choose one of {options}")
        post = {"privacy_level": privacy, "title": caption or "",
                "disable_comment": bool(info.get("comment_disabled")),
                "disable_duet": bool(info.get("duet_disabled")),
                "disable_stitch": bool(info.get("stitch_disabled")),
                "brand_content_toggle": False, "brand_organic_toggle": False}
        init = api("/v2/post/publish/video/init/", token, {"post_info": post, "source_info": source})
    else:
        if caption:
            print("note: drafts take no caption via the API; add it in the TikTok app")
        init = api("/v2/post/publish/inbox/video/init/", token, {"source_info": source})
    publish_id = init["publish_id"]
    print(f"publish_id={publish_id}")
    upload(init["upload_url"], path, size, chunk, count)
    done = {"SEND_TO_USER_INBOX", "PUBLISH_COMPLETE"}
    for _ in range(60):
        st = api("/v2/post/publish/status/fetch/", token, {"publish_id": publish_id})
        s = st.get("status")
        print(f"status={s}")
        if s in done:
            return
        if s == "FAILED":
            sys.exit(f"failed: {st.get('fail_reason')}")
        time.sleep(5)
    sys.exit("timed out waiting for TikTok to process the video")


def main(argv=None):
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("authorize-url"); a.add_argument("--state")
    c = sub.add_parser("connect"); c.add_argument("code")
    po = sub.add_parser("post"); po.add_argument("video"); po.add_argument("--caption", default="")
    po.add_argument("--mode", choices=["draft", "direct"], default="draft")
    po.add_argument("--privacy", default="SELF_ONLY")
    args = p.parse_args(argv)
    if args.cmd == "authorize-url":
        print(authorize_url(os.environ.get("TIKTOK_CLIENT_KEY", "sbawoopwy4eexd1nc7"),
                            args.state or secrets.token_urlsafe(12)))
    elif args.cmd == "connect":
        cmd_connect(args.code)
    else:
        cmd_post(args.video, args.caption, args.mode, args.privacy)


if __name__ == "__main__":
    main()
