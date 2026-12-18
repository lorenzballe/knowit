import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
sys.path.append(str(Path(__file__).parents[1] / "cards"))
import fetch as F  # noqa: E402
import filter as FL  # noqa: E402
import media as M  # noqa: E402
import platforms as S  # noqa: E402
import watch  # noqa: E402


def test_score_vs_median():
    assert F.score(300, [100, 100, 300]) == 3.0
    assert F.score(5, []) == 0.0


def test_chapters_and_links():
    d = "0:00 Intro\n1:02:03 - End\nsee https://ex.org/a. and https://youtu.be/x"
    assert F.chapters(d) == ["Intro", "End"]
    assert F.links(d) == ["https://ex.org/a"]


def test_dedupe():
    known = [FL.norm("Octopuses have three hearts and blue blood")]
    assert FL.is_duplicate("Octopuses have three hearts, and blue blood!", known)
    assert not FL.is_duplicate("Tambora cooled Europe in 1816", known)


def test_fake_run_schema(tmp_path):
    out = tmp_path / "leads.json"
    assert watch.main(["--fake", "--media", "--out", str(out), "--state", str(tmp_path / "s.json"),
                       "--report", str(tmp_path / "r.md")]) == 0
    leads = json.loads(out.read_text())
    assert leads and all(set(l) == set(FL.LEADS_KEYS) for l in leads)
    assert not any("VPN" in l["title"] for l in leads)
    assert all(l["visual"] for l in leads)
    from generate import load_leads  # the consumer accepts it, visual included
    assert len(load_leads(out)) == len(leads)
    assert "rejected" in (tmp_path / "r.md").read_text()


def test_one_bad_video_does_not_stop():
    def boom(*_):
        raise RuntimeError("bad")
    boom.tokens_in = boom.tokens_out = 0
    rej = []
    assert FL.filter_videos(F.fake_videos(), boom, [], max_tokens=10, rejected=rej) == []
    assert len(rej) == 3


def test_dry_run_needs_nothing(tmp_path):
    assert watch.main(["--dry-run", "--state", str(tmp_path / "s.json")]) == 0


def test_kill_switch_and_stubs(monkeypatch):
    yt = S.ADAPTERS["youtube"]
    assert yt.enabled({"enabled": True})
    monkeypatch.setenv("LEADS_YOUTUBE", "off")
    assert not yt.enabled({"enabled": True})
    errs = []
    assert S.ADAPTERS["tiktok"].videos({}, set(), top=5, errors=errs) == [] and errs


def test_captions_win_and_vtt(tmp_path):
    v = tmp_path / "a.vtt"
    v.write_text("WEBVTT\n\n00:00.000 --> 00:01.000\n<c>Three</c> hearts\n\n00:01.000 --> 00:02.000\nThree hearts\n")
    assert M.transcribe(None, v, "openai") == ("Three hearts", "captions", 0.0)
    assert M.transcribe(None, None, "captions-only")[1] == "none"
