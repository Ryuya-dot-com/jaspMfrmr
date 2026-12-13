"""Check fresh plot rendering in the module installed in JASP Desktop."""

import argparse
import json
from pathlib import Path
import subprocess
import tempfile
import zipfile


def check_wright_map(jasp, example):
    with tempfile.TemporaryDirectory() as work:
        test_file = Path(work) / "wright-map.jasp"
        with zipfile.ZipFile(example) as src, zipfile.ZipFile(test_file, "w") as out:
            for item in src.infolist():
                data = src.read(item)
                if item.filename == "analyses.json":
                    document = json.loads(data)
                    analysis, = document["analyses"]
                    if (analysis["name"] != "ratingScale" or analysis["options"].get("wrightMap")
                            or "wrightMap" in analysis["results"]):
                        raise ValueError("Choose a rating-scale example without a saved Wright map.")
                    analysis["options"]["wrightMap"] = True
                    data = json.dumps(document, ensure_ascii=False).encode()
                out.writestr(item, data)

        command = [str(jasp), "--unitTest", str(test_file)]
        saved = subprocess.run([*command, "--save"], capture_output=True, text=True)
        # Desktop can return 1 when the new result differs from the original.
        if saved.returncode not in (0, 1):
            raise RuntimeError(saved.stdout + saved.stderr)
        with zipfile.ZipFile(test_file) as archive:
            analysis, = json.loads(archive.read("analyses.json"))["analyses"]
            plot = analysis["results"].get("wrightMap", {})
            if plot.get("status") != "complete" or plot.get("error") or not plot.get("data"):
                raise RuntimeError(f"Wright map was not rendered: {plot.get('error', plot.get('status'))}")
            if not archive.read(plot["data"]).startswith(b"\x89PNG\r\n\x1a\n"):
                raise ValueError("The saved plot is not a PNG.")
        reopened = subprocess.run(command, capture_output=True, text=True)
        if reopened.returncode or "The results are the same!" not in reopened.stdout + reopened.stderr:
            raise RuntimeError(reopened.stdout + reopened.stderr)
        print("Wright map generated, saved and reopened successfully.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("jasp", type=Path, help="Path to the JASP Desktop executable")
    parser.add_argument("--example", type=Path, default=Path(__file__).resolve().parents[1] /
                        "inst/examples/speaking-wide.jasp")
    args = parser.parse_args()
    check_wright_map(args.jasp, args.example)
