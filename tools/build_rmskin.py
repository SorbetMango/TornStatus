#!/usr/bin/env python3
"""Build dist/TornStatus-<version>.rmskin from the committed tree. Run from the repo root.

Packs HEAD through `git archive`, never the working folder, so a local API key
in UserVariables.inc cannot end up in a release. Test and development files are
left out. Format per Rainmeter's DialogPackage.cpp: a zip holding RMSKIN.ini and
Skins/<name>/..., followed by a footer of int64 size, a flags byte and "RMSKIN\\0".
"""
import io
import os
import re
import struct
import subprocess
import sys
import tarfile
import zipfile

SKIN = "TornStatus"
INCLUDE = ("@Resources/", "StatusBar/", "Popups/", "Settings/")
EXTRA = ("LICENSE",)


def main():
    archive = subprocess.run(["git", "archive", "--format=tar", "HEAD"], check=True, capture_output=True).stdout
    files = {}
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for member in tar.getmembers():
            if member.isfile() and (member.name.startswith(INCLUDE) or member.name in EXTRA):
                files[member.name] = tar.extractfile(member).read()

    user_vars = files["@Resources/UserVariables.inc"].decode("ascii")
    if re.search(r"^APIKey=[ \t]*\S", user_vars, re.M):
        sys.exit("Refusing to build: UserVariables.inc in HEAD contains an API key")
    for name, data in files.items():
        if name.endswith(".ini") and not data.startswith(b"\xff\xfe"):
            sys.exit(f"Refusing to build: {name} is not UTF-16 LE")

    version = re.search(r"^SkinVersion=(.+?)\s*$", files["@Resources/SystemVariables.inc"].decode("ascii"), re.M).group(1)
    manifest = "\r\n".join([
        "[rmskin]",
        f"Name={SKIN}",
        "Author=Sorbeta_Mango",
        f"Version={version}",
        "MinimumRainmeter=4.5.0.0",
        "MinimumWindows=6.1",
        "LoadType=Skin",
        f"Load={SKIN}\\Settings\\Settings.ini",
        f"VariableFiles={SKIN}\\@Resources\\UserVariables.inc",
        "",
    ])

    os.makedirs("dist", exist_ok=True)
    target = os.path.join("dist", f"{SKIN}-{version}.rmskin")
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as package:
        package.writestr("RMSKIN.ini", manifest.encode("ascii"))
        for name in sorted(files):
            package.writestr(f"Skins/{SKIN}/{name}", files[name])

    size = os.path.getsize(target)
    with open(target, "ab") as package:
        package.write(struct.pack("<qB", size, 0) + b"RMSKIN\0")
    print(f"{target}: {len(files)} files, {size + 16} bytes")


if __name__ == "__main__":
    main()
