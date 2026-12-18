"""Build an APK-free Magisk ZIP from an explicit allowlist, using Python 3."""
import hashlib
from pathlib import Path
import sys
import zipfile

ROOT = Path(__file__).resolve().parent
FILES = (
    "META-INF/com/google/android/update-binary",
    "META-INF/com/google/android/updater-script",
    "customize.sh", "module.prop", "post-fs-data.sh", "profile.sh", "service.sh",
)


def build(output):
    with zipfile.ZipFile(output, "x") as archive:
        for name in FILES:
            src = ROOT / Path(name).name
            if src.resolve() != src:
                raise ValueError("Unexpected link: " + name)
            data = src.read_text(encoding="utf-8").encode("utf-8")
            if b"\0" in data:
                raise ValueError("Unexpected binary")
            info = zipfile.ZipInfo(name)
            info.create_system = 3
            executable = name.endswith((".sh", "update-binary"))
            info.external_attr = (0o100755 if executable else 0o100644) << 16
            archive.writestr(info, data)
    print(hashlib.sha256(output.read_bytes()).hexdigest(), output.name)


if __name__ == "__main__":
    build(Path(sys.argv[1] if len(sys.argv) > 1 else "ColorOS-Wallet-Bridge.zip"))
