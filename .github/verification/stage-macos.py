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

def loads(path):
    names = []
    for line in capture("otool","-L",path).splitlines()[1:]:
        dep = line.strip().split(" (compatibility version")[0]
        if dep != path.name:
            names.append(dep)
    return names

def external_native(pkg):
    return any(dep.startswith(("/opt/","/usr/local/","/Library/","/Users/")) for so in pkg.rglob("*.so") for dep in loads(so))

for pkg in sorted(installed.iterdir()):
    if not (pkg / "DESCRIPTION").is_file():
        continue
    source = pkg
    for candidate in bundled[pkg.name]:
        if all(field(pkg,k) == field(candidate,k) for k in ("Package","Version","RemoteSha")):
            source = candidate
            break
    if source == pkg and pkg.name != "mfrmr" and external_native(pkg) and bundled[pkg.name]:
        source = bundled[pkg.name][0]
    print(pkg.name, field(source,"Version"), "JASP" if source != pkg else "release")
    shutil.copytree(source, stage / pkg.name, symlinks=False)

# Some platform-supplied releases introduce additional R imports.
standard = set()
for lib in contents.glob("Frameworks/R.framework/Versions/*/Resources/library"):
    for p in lib.glob("*/DESCRIPTION"):
        if field(p.parent, "Priority") == "base":
            standard.add(field(p.parent, "Package"))
def imports(pkg):
    desc = (pkg/"DESCRIPTION").read_text(errors="replace")
    desc = re.sub(r"\n[ \t]+", " ", desc)
    for key in ("Depends","Imports","LinkingTo"):
        match=re.search(r"^"+key+r":\s*(.+)$",desc,re.M)
        if match:
            yield from [part.split("(")[0].strip() for part in match[1].split(",")]
queue=list(stage.iterdir())
while queue:
    pkg=queue.pop()
    for name in imports(pkg):
        if not name or name=="R" or name in standard or (stage/name).exists():
            continue
        if not bundled[name]:
            raise RuntimeError(f"Unresolved import {name} for {pkg.name}")
        print("Additional JASP dependency",name,field(bundled[name][0],"Version"))
        shutil.copytree(bundled[name][0],stage/name,symlinks=False)
        queue.append(stage/name)
# Compile the release engine against JASP's R without host library references.
subprocess.run(["bash",Path(__file__).with_name("compile-engine.sh"), stage], check=True)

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
    deps = loads(path)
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
