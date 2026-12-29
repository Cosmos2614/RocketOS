import os
from pathlib import Path
import shlex
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class ReleaseVersionTest(unittest.TestCase):
    def test_package_identity_follows_release_version(self):
        work = ROOT / "work"
        work.mkdir(exist_ok=True)
        for version in ("0.1.2", "0.9.7"):
            with self.subTest(version=version), tempfile.TemporaryDirectory(dir=work) as temporary:
                fixture = Path(temporary)
                (fixture / "scripts").mkdir()
                (fixture / "config").mkdir()
                (fixture / "packaging").mkdir()
                shutil.copy(ROOT / "scripts/build-debs.sh", fixture / "scripts")
                shutil.copy(ROOT / "config/release.env", fixture / "config")
                shutil.copytree(ROOT / "packaging/rocketos-base", fixture / "packaging/rocketos-base")
                environment = dict(os.environ, ROCKETOS_VERSION=version, DEBIAN_SUITE="bookworm")
                subprocess.run(["bash", str(fixture / "scripts/build-debs.sh")],
                               env=environment, check=True, capture_output=True)
                package = fixture / f"out/debs/rocketos-base_{version}_all.deb"
                declared = subprocess.check_output(["dpkg-deb", "-f", str(package), "Version"], text=True).strip()
                subprocess.run(["dpkg-deb", "-x", str(package), str(fixture / "unpacked")], check=True)
                content = (fixture / "unpacked/etc/os-release").read_text()
                identity = dict(token.split("=", 1) for token in shlex.split(content))
                self.assertEqual(declared, version)
                self.assertEqual(identity["VERSION_ID"], declared)
                self.assertEqual(identity["VERSION"], f"{version} (Ignition)")
                self.assertEqual(identity["PRETTY_NAME"], f"RocketOS {version} (Ignition)")
                self.assertEqual(identity["VERSION_CODENAME"], "bookworm")
                self.assertEqual(identity["ROCKETOS_CREATOR"], "Mr.Mars")
                self.assertNotIn("@ROCKETOS_VERSION@", content)


if __name__ == "__main__":
    unittest.main()
