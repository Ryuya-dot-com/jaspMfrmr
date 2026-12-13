"""Build JASP examples that calculate their results in the reader's language on opening."""
import json
from pathlib import Path
from zipfile import ZipFile


def write_starter(example, destination):
    with ZipFile(example) as source, ZipFile(destination, "w") as target:
        for member in source.infolist():
            if member.filename.startswith("resources/"):
                continue  # Cached results and plots belong to the saved language.
            data = source.read(member)
            if member.filename == "analyses.json":
                document = json.loads(data)
                document["autoSaveDescription"] = ""
                for analysis in document["analyses"]:
                    analysis["status"] = "empty"
                    for key in ("results", "progress", "plotEdits", "rSources", "userdata"):
                        analysis[key] = None
                data = json.dumps(document, ensure_ascii=False).encode("utf-8")
            elif member.filename == "index.html":
                data = b'<!doctype html><html><head><meta charset="utf-8"></head><body></body></html>'
            target.writestr(member, data)


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    for examples in (root / "inst" / "examples", root / "gallery"):
        starters = examples / "start"
        starters.mkdir(exist_ok=True)
        for example in sorted(examples.glob("*.jasp")):
            write_starter(example, starters / example.name)
