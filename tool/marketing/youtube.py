#!/usr/bin/env python3
"""Post Shorts to the owner's YouTube channel through the YouTube Data API v3.
Run from .github/workflows/youtube.yml.

  youtube.py authorize-url
  youtube.py connect <code or the whole http://localhost/?code=... address>
  youtube.py post <video.mp4 or https URL> --title T --description D --privacy private|unlisted|public

Env: YOUTUBE_CLIENT_ID, YOUTUBE_CLIENT_SECRET and GOOGLE_APPLICATION_CREDENTIALS
(Firebase admin key; the refresh token lives in the admin-only Firestore doc
ops/youtube). Tokens are never printed. A Short is a vertical video of up to
three minutes; YouTube files it under Shorts on its own.
"""
import argparse, json, os, sys, tempfile, time, urllib.error, urllib.parse, urllib.request

TOKEN = "https://oauth2.googleapis.com/token"
AUTHORIZE = "https://accounts.google.com/o/oauth2/v2/auth"
UPLOAD = "https://www.googleapis.com/upload/youtube/v3/videos?uploadType=resumable&part=snippet,status"
CHANNEL = "https://www.googleapis.com/youtube/v3/channels?part=snippet&mine=true"
REDIRECT_URI = "http://localhost"
SCOPES = "https://www.googleapis.com/auth/youtube.upload https://www.googleapis.com/auth/youtube.readonly"
DOC = ("ops", "youtube")


def env(name):
    v = os.environ.get(name)
    if not v:
        sys.exit(f"{name} is not set")
    return v


def http(method, url, data=None, headers=None):
    req = urllib.request.Request(url, data=data, method=method, headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=600) as r:
            return r.status, r.read(), r.headers
    except urllib.error.HTTPError as e:
        return e.code, e.read(), e.headers


def authorize_url(client_id):
    q = urllib.parse.urlencode({"client_id": client_id, "redirect_uri": REDIRECT_URI, "response_type": "code",
                                "scope": SCOPES, "access_type": "offline", "prompt": "consent"})
    return f"{AUTHORIZE}?{q}"


def code_of(text):
    text = text.strip()
    if "code=" in text:
        text = urllib.parse.parse_qs(urllib.parse.urlparse(text).query).get("code", [""])[0]
    return urllib.parse.unquote(text)


def token_request(params):
    status, raw, _ = http("POST", TOKEN, urllib.parse.urlencode(params).encode(),
                          {"Content-Type": "application/x-www-form-urlencoded"})
    data = json.loads(raw or b"{}")
    if status != 200 or "access_token" not in data:
        sys.exit(f"token request failed ({status}): {data.get('error')} {data.get('error_description')}")
    if os.environ.get("GITHUB_ACTIONS"):
        for k in ("access_token", "refresh_token"):
            if data.get(k):
                print(f"::add-mask::{data[k]}")
    return data


def doc():
    import firebase_admin
    from firebase_admin import firestore
    if not firebase_admin._apps:
        firebase_admin.initialize_app()
    return firestore.client().collection(DOC[0]).document(DOC[1])


def channel_title(token):
    status, raw, _ = http("GET", CHANNEL, headers={"Authorization": f"Bearer {token}"})
    items = json.loads(raw or b"{}").get("items") or []
    return items[0]["snippet"]["title"] if status == 200 and items else None


def cmd_connect(code):
    t = token_request({"client_id": env("YOUTUBE_CLIENT_ID"), "client_secret": env("YOUTUBE_CLIENT_SECRET"),
                       "code": code_of(code), "grant_type": "authorization_code", "redirect_uri": REDIRECT_URI})
    if not t.get("refresh_token"):
        sys.exit("no refresh token returned: authorize again with the link from authorize-url")
    doc().set({"refresh_token": t["refresh_token"], "scope": t.get("scope"), "updated_at": int(time.time())},
              merge=True)
    print(f"connected channel={channel_title(t['access_token'])!r} scope={t.get('scope')}")


def access_token():
    snap = doc().get()
    if not snap.exists or not snap.get("refresh_token"):
        sys.exit("not connected: run the connect action first")
    return token_request({"client_id": env("YOUTUBE_CLIENT_ID"), "client_secret": env("YOUTUBE_CLIENT_SECRET"),
                          "grant_type": "refresh_token", "refresh_token": snap.get("refresh_token")})["access_token"]


def fetch(src):
    if not src.startswith("http"):
        return src
    fd, path = tempfile.mkstemp(suffix=".mp4")
    with urllib.request.urlopen(src, timeout=300) as r, os.fdopen(fd, "wb") as f:
        f.write(r.read())
    return path


def cmd_post(src, title, description, privacy):
    token = access_token()
    path = fetch(src)
    size = os.path.getsize(path)
    meta = {"snippet": {"title": title[:100], "description": description, "categoryId": "27"},
            "status": {"privacyStatus": privacy, "selfDeclaredMadeForKids": False}}
    status, raw, headers = http("POST", UPLOAD, json.dumps(meta).encode(),
                                {"Authorization": f"Bearer {token}", "Content-Type": "application/json; charset=UTF-8",
                                 "X-Upload-Content-Type": "video/mp4", "X-Upload-Content-Length": str(size)})
    if status != 200 or not headers.get("Location"):
        sys.exit(f"upload start failed ({status}): {raw[:300]!r}")
    with open(path, "rb") as f:
        status, raw, _ = http("PUT", headers["Location"], f.read(),
                              {"Authorization": f"Bearer {token}", "Content-Type": "video/mp4"})
    data = json.loads(raw or b"{}")
    if status not in (200, 201) or "id" not in data:
        sys.exit(f"upload failed ({status}): {raw[:300]!r}")
    print(f"posted https://youtube.com/shorts/{data['id']} privacy={data.get('status', {}).get('privacyStatus')}")


def main(argv=None):
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("authorize-url")
    c = sub.add_parser("connect"); c.add_argument("code")
    po = sub.add_parser("post"); po.add_argument("video")
    po.add_argument("--title", required=True); po.add_argument("--description", default="")
    po.add_argument("--privacy", choices=["private", "unlisted", "public"], default="private")
    a = p.parse_args(argv)
    if a.cmd == "authorize-url":
        print(authorize_url(env("YOUTUBE_CLIENT_ID")))
    elif a.cmd == "connect":
        cmd_connect(a.code)
    else:
        cmd_post(a.video, a.title, a.description, a.privacy)


if __name__ == "__main__":
    main()
