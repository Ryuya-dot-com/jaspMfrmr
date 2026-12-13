"""Prepare a separate developer library for JASP 0.99 on Apple Silicon."""

import argparse
from email.parser import Parser
import json
from pathlib import Path
import platform
import shutil
import subprocess
import tempfile


def link_to_jasp(binary):
    dependencies = subprocess.check_output(["otool", "-L", binary], text=True)
    changes = []
    for line in dependencies.splitlines()[1:]:
        library = line.strip().partition(" (")[0]
        if library.startswith("/Library/Frameworks/R.framework/") and "/Resources/lib/" in library:
            target = "@executable_path/../Frameworks/R.framework/Versions/Current/Resources/lib/"
            changes.extend(["-change", library, target + Path(library).name])
    if changes:
        subprocess.run(["install_name_tool", *changes, binary], check=True)
        subprocess.run(["codesign", "--force", "--sign", "-", binary], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("library", type=Path, help="restored R 4.5 project library containing jaspMfrmr")
    parser.add_argument("destination", type=Path, help="new directory for the JASP developer library")
    args = parser.parse_args()
    if (platform.system(), platform.machine()) != ("Darwin", "arm64"):
        parser.error("This helper targets macOS arm64.")
    dest = args.destination.expanduser().resolve()
    src = args.library.expanduser().resolve()
    if dest.exists() or src == dest or src in dest.parents:
        parser.error("Choose a new destination outside the R project library.")
    project = Path(__file__).resolve().parents[1]
    lock = json.loads((project / "renv.lock").read_text())
    packages = {name: record["Version"] for name, record in lock["Packages"].items()}
    packages["jaspMfrmr"] = next(line.split()[1] for line in (project / "DESCRIPTION").read_text().splitlines()
                                 if line.startswith("Version:"))
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as work:
        stage = Path(work) / "library"
        for name, version in packages.items():
            metadata = (src / name / "DESCRIPTION").read_text()
            description = metadata.splitlines()
            if f"Version: {version}" not in description or not any(line.startswith("Built: R 4.5.") for line in description):
                parser.error(f"Restore and install {name} {version} under R 4.5 before continuing.")
            if name in ("jaspBase", "jaspGraphs"):
                sha = lock["Packages"][name]["RemoteSha"]
                if f"RemoteSha: {sha}" not in description:
                    parser.error(f"Restore the locked {name} commit {sha} before preparing the plotting runtime.")
            if name == "mfrmr":
                engine = Parser().parsestr(metadata)
                pin = lock["Packages"][name]
                url = pin["RemoteUrl"]
                if (engine.get("Repository") != pin["Repository"] or
                        (engine.get("RemoteUrl", "").strip() != url and
                         engine.get("RemotePkgRef", "").strip() != "mfrmr=url::" + url)):
                    parser.error("Restore mfrmr from the locked R-universe archive before preparing the library.")
            package = stage / name
            shutil.copytree(src / name, package)
            for binary in (*package.rglob("*.so"), *package.rglob("*.dylib")):
                link_to_jasp(binary)
        stage.rename(dest)
    print(dest)


if __name__ == "__main__":
    main()
