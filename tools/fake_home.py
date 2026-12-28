#!/usr/bin/env python3
"""Builds a made-up home folder for trying Bloodlet's window: fake_home.py DIR [FILES]

DIR must not exist. It gets Xcode projects of different sizes in DerivedData, 2000 small projects with
node_modules, some folders nobody may open, and FILES small files (default 120000) spread over deep folders so a scan takes a while.
Nothing is read from the real home folder. Remove it with `chmod -R u+rwx DIR; rm -rf DIR`.
"""
import os, random, sys

dest = os.path.abspath(sys.argv[1])
many = int(sys.argv[2]) if len(sys.argv) > 2 else 120000
if os.path.exists(dest):
    sys.exit(f"fake_home: {dest} exists")
rng = random.Random(7)
home = dest
derived = f"{home}/Library/Developer/Xcode/DerivedData"

PLIST = """<?xml version="1.0"?>
<plist version="1.0">
<dict>
\t<key>LastAccessedDate</key>
\t<date>{date}</date>
\t<key>WorkspacePath</key>
\t<string>{path}</string>
</dict>
</plist>
"""

def blob(path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(os.urandom(size))

projects = [
    ("Atlas", 61, "2026-12-20T09:00:00Z"), ("Harbor", 34, "2026-10-02T09:00:00Z"), ("Lumen", 22, "2026-11-11T18:30:00Z"),
    ("Orchard", 15, "2026-06-30T12:00:00Z"), ("Ledger", 9, "2026-12-01T07:15:00Z"), ("Compass", 6, "2025-12-24T20:00:00Z"),
    ("Kiln", 3, "2026-12-27T08:00:00Z"), ("Notes", 1, "2026-09-09T09:09:09Z"),
]
for name, mb, date in projects:
    letters = "".join(rng.choice("abcdefghijklmnopqrstuvwxyz") for _ in range(28))
    base = f"{derived}/{name}-{letters}"
    os.makedirs(base)
    with open(f"{base}/info.plist", "w") as f:
        f.write(PLIST.format(date=date, path=f"{home}/dev/{name.lower()}/{name}.xcodeproj"))
    chunk = max(1, mb // 3)
    blob(f"{base}/Build/Products/Debug/{name}.app/{name}", chunk * 1_000_000)
    blob(f"{base}/Build/Intermediates/{name}.build/objects.o", chunk * 1_000_000)
    blob(f"{base}/Index.noindex/DataStore/store", max(mb - 2 * chunk, 0) * 1_000_000 + 1000)
blob(f"{derived}/ModuleCache.noindex/Clang/cache", 14_000_000)
blob(f"{derived}/SDKStatCaches.noindex/stat", 3_000_000)

for i in range(2000):
    blob(f"{home}/dev/lab/p{i}/node_modules/dep/index.js", 100 + i)
    blob(f"{home}/dev/lab/p{i}/package.json", 2)

# A path of two thousand characters would break some tools, so names stay short and folders deep.
blob(f"{home}/Documents/Taxes/2025/return.pdf", 5_000_000)
blob(f"{home}/Movies/clip.mov", 40_000_000)
PER = 1
many_left = many
folder = 0
while many_left > 0:
    here = f"{home}/Library/Caches/com.example.app{folder % 40}/v{folder // 4000}/d{folder}"
    os.makedirs(here)
    for i in range(min(PER, many_left)):
        with open(f"{here}/f{i}", "wb") as f:
            f.write(b"x")
    many_left -= PER
    folder += 1

for name in ("Library/Mail", "Library/Application Support/Locked", "Pictures/Private"):
    blob(f"{home}/{name}/secret", 20_000)
    os.chmod(f"{home}/{name}", 0)
os.makedirs(f"{home}/Library/Group Containers/example")
os.symlink("/", f"{home}/link_to_root")
print(dest)
