"""The bundle leaves with one signature, the owner's, and the one it came with gone."""

import shutil
import subprocess
import tempfile
import unittest
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
JAVA = shutil.which('jarsigner') and shutil.which('keytool')


def key(path: Path, alias: str, password: str) -> None:
    subprocess.run(
        ['keytool', '-genkeypair', '-keystore', str(path), '-alias', alias, '-storepass', password,
         '-keypass', password, '-keyalg', 'RSA', '-keysize', '2048', '-validity', '10000',
         '-dname', f'CN={alias}'],
        check=True, capture_output=True)


@unittest.skipUnless(JAVA, 'needs Java')
class Signed(unittest.TestCase):
    def setUp(self):
        self.room = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.room)
        (self.room / 'tool/release').mkdir(parents=True)
        (self.room / 'android/app').mkdir(parents=True)
        shutil.copy(HERE / 'firma_android.sh', self.room / 'tool/release')
        self.downloads = self.room / 'home/Downloads'
        self.downloads.mkdir(parents=True)
        # A bundle signed with a debug key, zipped as GitHub hands it over.
        bundle = self.room / 'app-release.aab'
        with zipfile.ZipFile(bundle, 'w') as z:
            z.writestr('base/manifest/AndroidManifest.xml', 'com.astuto.app')
        debug = self.room / 'debug.jks'
        key(debug, 'androiddebugkey', 'android')
        subprocess.run(['jarsigner', '-keystore', str(debug), '-storepass', 'android', '-sigfile', 'ANDROIDD',
                        str(bundle), 'androiddebugkey'], check=True, capture_output=True)
        self.zip = self.downloads / 'astute-aab-1.0.3-10.zip'
        with zipfile.ZipFile(self.zip, 'w') as z:
            z.write(bundle, 'app-release.aab')

    def owner(self, where='upload.jks', password='pa ss$1'):
        key(self.room / 'android/app' / 'upload.jks', 'upload', 'pa ss$1')
        (self.room / 'android/key.properties').write_text(
            f'storePassword={password}\nkeyPassword={password}\nkeyAlias=upload\nstoreFile={where}\n')

    def sign(self, *args):
        return subprocess.run(['bash', str(self.room / 'tool/release/firma_android.sh'), *args],
                              capture_output=True, text=True, env={'HOME': str(self.room / 'home'), 'PATH': '/usr/bin:/bin'})

    def test_the_newest_download_is_signed_with_the_owners_key_alone(self):
        self.owner()
        before = self.zip.read_bytes()
        done = self.sign()
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        signed = self.downloads / 'astute-aab-1.0.3-10-firmato.aab'
        self.assertIn(str(signed), done.stdout)
        with zipfile.ZipFile(signed) as z:
            marks = [n for n in z.namelist() if n.startswith('META-INF/') and n.endswith(('.RSA', '.SF'))]
            self.assertIn('base/manifest/AndroidManifest.xml', z.namelist())
        self.assertEqual(sorted(marks), ['META-INF/UPLOAD.RSA', 'META-INF/UPLOAD.SF'])
        self.assertEqual(self.zip.read_bytes(), before)

    def test_a_bundle_named_by_hand(self):
        self.owner(where=str(self.room / 'android/app/upload.jks'))
        done = self.sign(str(self.room / 'app-release.aab'))
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        self.assertTrue((self.room / 'app-release-firmato.aab').exists())

    def test_what_is_missing_is_said_in_words(self):
        done = self.sign()
        self.assertEqual(done.returncode, 1)
        self.assertIn('key.properties', done.stdout)
        self.owner(password='wrong!')
        done = self.sign()
        self.assertEqual(done.returncode, 1)
        self.assertIn('la firma non è riuscita', done.stdout)
        self.assertEqual([p.name for p in self.downloads.iterdir()], ['astute-aab-1.0.3-10.zip'])


if __name__ == '__main__':
    unittest.main()
