"""Stage the locked packages and bind their native libraries to the JASP runtime."""
import os
import re
import shutil
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

contents, installed, stage = map(Path, sys.argv[1:])
stage.mkdir()
def field(path, key):
    match = re.search(r"^" + key + r":\s*([^\r\n]+)", (path / "DESCRIPTION").read_text(errors="replace"), re.M)
    return match.group(1).strip() if match else ""

bundled = defaultdict(list)
for desc in contents.rglob("DESCRIPTION"):
    if desc.is_file():
        bundled[field(desc.parent,"Package")].append(desc.parent)

def capture(*args):
    return subprocess.check_output(args, text=True)

for pkg in sorted(installed.iterdir()):
    if not (pkg / "DESCRIPTION").is_file():
        continue
    source = pkg
    for candidate in bundled[pkg.name]:
        if all(field(pkg,k) == field(candidate,k) for k in ("Package","Version","RemoteSha")):
            source = candidate
            break
    print(pkg.name, field(pkg,"Version"), "JASP" if source != pkg else "release")
    shutil.copytree(source, stage / pkg.name, symlinks=False)

available = defaultdict(list)
for file in contents.rglob("*.dylib"):
    if file.is_file():
        available[file.name].append(file)

def shipped_path(name):
    matches = available.get(name, [])
    if not matches:
        return None
    chosen = min(matches, key=lambda p: (not str(p).startswith(str(contents/"Frameworks")), len(str(p))))
    return "@executable_path/../" + str(chosen.relative_to(contents))

unknown = set()
for path in stage.rglob("*"):
    if not path.is_file() or path.is_symlink():
        continue
    with path.open("rb") as stream:
        if stream.read(4) not in (b"\xcf\xfa\xed\xfe", b"\xca\xfe\xba\xbe", b"\xca\xfe\xba\xbf"):
            continue
    deps = [line.strip().split(" (compatibility version")[0] for line in capture("otool","-L",path).splitlines()[1:]]
    changes = []
    for dep in deps:
        if dep.startswith(("@","/System/Library/","/usr/lib/")):
            continue
        new = shipped_path(Path(dep).name)
        if not new:
            unknown.add((path.relative_to(stage).parts[0],dep))
        else:
            changes.extend(["-change",dep,new])
    if changes:
        path.chmod(path.stat().st_mode | 0o200)
        subprocess.run(["install_name_tool", *changes, path], check=True)
        subprocess.run(["codesign","--force","--sign","-",path],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
if unknown:
    for pkg, dep in sorted(unknown):
        print("Missing in JASP:",pkg,dep)
    sys.exit(1)
