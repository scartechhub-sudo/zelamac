#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Gives the upstream sources ZelaMac's own identity. Safe to run again, so it
also runs after every merge from upstream. Copyright headers, comments and the
credits stay as they are."""
import re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LITERAL = re.compile(r'"(?:[^"\\]|\\.)*"')
NAME = re.compile(r'(?<![A-Za-z0-9_/.@-])Vorssaint(?![A-Z_])')  # keeps VorssaintXyz keys, covers inflected forms
IDS = [("com.vorssaint.utils", "app.zelamac"),
       ("vorssaint-dev-new-file", "zelamac-dev-new-file"),
       ("vorssaint-new-file", "zelamac-new-file"),
       ("/etc/sudoers.d/vorssaint-clamshell", "/etc/sudoers.d/zelamac-clamshell"),
       ('var folder = "vorssaint"', 'var folder = "zelamac"'),
       (".config/vorssaint", ".config/zelamac"), ("dotfiles/vorssaint/", "dotfiles/zelamac/"),
       ("$XDG_CONFIG_HOME/vorssaint/", "$XDG_CONFIG_HOME/zelamac/"),
       ("3D485NHW29", "ZELAMAC000")]  # not a real team: signature checks fail closed
KEEP = {"Sources/Vorssaint/Core/AppInfo.swift", "Tools/zela-rebrand.py"}

def ids(text):
    for old, new in IDS: text = text.replace(old, new)
    return text

def swift(text):
    out = []
    in_block = False
    for line in text.split("\n"):
        code = line.lstrip()
        if not code.startswith("//"):
            quotes = line.count('"""')
            line = NAME.sub("ZelaMac", line) if in_block and not quotes else LITERAL.sub(lambda m: NAME.sub("ZelaMac", m[0]), line)
            if quotes % 2: in_block = not in_block
        out.append(ids(line))
    return "\n".join(out)

changed = 0
def write(path, new):
    global changed
    if path.read_text() != new:
        path.write_text(new); changed += 1

for folder in ("Sources", "Tests"):
    for p in (ROOT / folder).rglob("*.swift"):
        name = str(p.relative_to(ROOT))
        if name not in KEEP and not name.startswith("Sources/Vorssaint/Fork/"): write(p, swift(p.read_text()))
for p in [*(ROOT / "Resources").rglob("*.strings"), *(ROOT / "Resources").rglob("*.plist")]:
    write(p, ids(NAME.sub("ZelaMac", p.read_text())))
old = ROOT / "Resources/com.vorssaint.utils.fan-control.plist"
if old.exists(): subprocess.run(["git", "mv", "-f", str(old), str(ROOT / "Resources/app.zelamac.fan-control.plist")], check=True, cwd=ROOT)

p = ROOT / "build.sh"; t = ids(p.read_text())
t = t.replace('"Vorssaint (Developer)"', '"ZelaMac (Developer)"').replace('"VorssaintDeveloper"', '"ZelaMacDeveloper"')
t = t.replace('APP_NAME="Vorssaint"', 'APP_NAME="ZelaMac"').replace('EXECUTABLE="Vorssaint"', 'EXECUTABLE="ZelaMac"')
t = t.replace('"Vorssaint Utils Signing"', '"ZelaMac Signing"').replace("vorssaint-signing", "zelamac-signing")
t = t.replace('for legacy in "Vorss:Vorss" "Vorssaint Utils:VorssaintUtils"; do', 'for legacy in; do')
write(p, t)
for name in ("make-dmg.sh", "MakeDMGBackground.swift", "setup-signing.sh", "ci-setup-signing.sh", "uninstall.sh"):
    p = ROOT / "Tools" / name; t = ids(p.read_text())
    t = "\n".join(l if l.lstrip().startswith(("#", "//")) else re.sub(r"\bVorssaint( Utils)?\b", "ZelaMac", l) for l in t.split("\n"))
    write(p, t.replace("vorssaint-signing", "zelamac-signing"))
if "--vendor" in sys.argv:
    # A constant version on the upstream side, so ours never conflicts with it.
    p = ROOT / "Resources/Info.plist"
    text = p.read_text()
    for name, value in (("CFBundleShortVersionString", "1.0.0"), ("CFBundleVersion", "1")):
        text = re.sub(rf"(<key>{name}</key>\s*<string>)[^<]*", rf"\g<1>{value}", text)
    write(p, text)
print(f"{changed} files updated")
