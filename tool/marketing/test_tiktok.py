import os, sys, unittest, urllib.parse
sys.path.insert(0, os.path.dirname(__file__))
import tiktok as t

MB = 1024 * 1024


class Test(unittest.TestCase):
    def test_authorize_url(self):
        u = urllib.parse.urlparse(t.authorize_url("ck", "s1"))
        self.assertEqual(f"{u.scheme}://{u.netloc}{u.path}", "https://www.tiktok.com/v2/auth/authorize/")
        q = dict(urllib.parse.parse_qsl(u.query))
        self.assertEqual(q, {"client_key": "ck", "scope": "user.info.basic,video.upload,video.publish",
                             "response_type": "code", "redirect_uri": "https://astutetheapp.com/tiktok/callback/",
                             "state": "s1"})

    def test_small_whole(self):
        self.assertEqual(t.chunk_plan(3 * MB), (3 * MB, 1))
        self.assertEqual(t.chunk_plan(64 * MB), (64 * MB, 1))

    def test_large_split(self):
        size = 100 * MB + 123
        chunk, count = t.chunk_plan(size)
        self.assertEqual((chunk, count), (10 * MB, 10))
        r = t.chunk_ranges(size, chunk, count)
        self.assertEqual(r[0], (0, 10 * MB - 1))
        self.assertEqual(r[-1], (90 * MB, size - 1))
        self.assertEqual(sum(b - a + 1 for a, b in r), size)
        self.assertLessEqual(r[-1][1] - r[-1][0] + 1, 128 * MB)

    def test_empty(self):
        with self.assertRaises(ValueError):
            t.chunk_plan(0)


if __name__ == "__main__":
    unittest.main()
