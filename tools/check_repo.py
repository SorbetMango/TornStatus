#!/usr/bin/env python3
"""Repository rules that protect users and the API key. Run from the repo root.

Checks the committed content (the git index), not the working copy, so a local
UserVariables.inc holding a real key does not trip the check while a staged one does.
"""
import re
import subprocess
import sys

UTF16_INC = {"@Resources/Include/BarCommon.inc", "@Resources/Include/BarFull.inc"}
MOJIBAKE = re.compile("â€|â†|Ă—|đź|Ã—")
SKIN_TEXT = (".ini", ".inc", ".lua")
errors = []


def git(*args):
    return subprocess.run(("git",) + args, check=True, capture_output=True).stdout


def read_worktree(path):
    with open(path, "rb") as handle:
        return handle.read()


tracked = git("ls-files", "-z").decode("utf-8").split("\0")
tracked = [path for path in tracked if path]

for path in tracked:
    if path.startswith("@Resources/Cache/"):
        errors.append(f"{path}: API responses must not be tracked")

user_vars = git("show", ":@Resources/UserVariables.inc").decode("utf-8", "replace")
match = re.search(r"^APIKey=(.*)$", user_vars, re.M)
if match is None:
    errors.append("UserVariables.inc: APIKey entry is missing")
elif match.group(1).strip():
    errors.append("UserVariables.inc: a real API key is staged, it must stay empty in git")

for path in tracked:
    if not path.endswith(SKIN_TEXT):
        continue
    raw = read_worktree(path)
    if path.endswith(".ini") or path in UTF16_INC:
        if not raw.startswith(b"\xff\xfe"):
            errors.append(f"{path}: must be UTF-16 LE with BOM")
            continue
        text = raw.decode("utf-16")
    else:
        try:
            text = raw.decode("ascii")
        except UnicodeDecodeError as err:
            errors.append(f"{path}: must be pure ASCII ({err})")
            continue
    if MOJIBAKE.search(text):
        errors.append(f"{path}: contains mojibake")
    if "YourUsername" in text:
        errors.append(f"{path}: contains a placeholder URL")

for path in ("README.md",):
    if "YourUsername" in read_worktree(path).decode("utf-8"):
        errors.append(f"{path}: contains a placeholder URL")

versions = {
    "version.txt": read_worktree("version.txt").decode("ascii").strip(),
    "SystemVariables.inc": re.search(
        r"^SkinVersion=(.+?)\s*$", read_worktree("@Resources/SystemVariables.inc").decode("ascii"), re.M
    ).group(1),
}
if len(set(versions.values())) != 1:
    errors.append(f"version mismatch: {versions}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"OK: {len(tracked)} tracked files checked")
