"""Runs the Python prototype of the sorting and writes every channel it makes.

The port in Dart is checked against this output: test/prototype_test.dart
for the invented list of test/fixtures/sorting, and locally for the real
test list (which never leaves donnees-locales/).

Usage, from the repository root:
    python -I packages/sorting/tool/prototype_dump.py <list folder> <output.json> [channels.json]

The list folder holds get_live_categories.json and get_live_streams.json.
channels.json is the iptv-org database, or a part of it; by default, the
one of the list folder.

The prototype groups channels by guide identifier in the order of a Python
set, which depends on a random hash seed: the script runs it again with a
fixed seed, so that its output never changes from one run to the next.
"""
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
PROTOTYPE = os.path.join(ROOT, "outils", "rangement", "rangement.py")
DICTIONARY = os.path.join(ROOT, "outils", "rangement", "dictionnaire.txt")
# The prototype ends with examples for the mockups, which need channels of
# the real list: it is run up to them.
EXAMPLES = "# ---------------------------------------------------------------- exemples"


def run(folder, output, references):
    source = open(PROTOTYPE, encoding="utf-8").read()
    source = source[:source.index(EXAMPLES)]
    sys.argv = [PROTOTYPE, folder, references, DICTIONARY, os.devnull, os.devnull]
    scope = {"__name__": "prototype", "__file__": PROTOTYPE}
    exec(compile(source, PROTOTYPE, "exec"), scope)
    channels = []
    for c in scope["out"]:
        event = c["event"]
        channels.append({
            "name": c["name"],
            "country": c["country"],
            "genre": c["genre"],
            "sub": c["sub"],
            "versions": c["versions"],
            "tnt": c["tnt"],
            "event": None if event is None else {
                "title": event["title"], "competition": event["sub"], "start": event["s"], "end": event["e"],
            },
            "entries": sorted(raw for _, raw in c["raw"]),
        })
    stats = scope["st_out"]
    result = {
        "summary": {
            "entries": stats["rawEntries"],
            "categories": stats["rawGroups"],
            "separators": stats["separators"],
            "junk": stats["junk"],
            "typos": len(scope["merged_typos"]),
            "missingNumbered": stats["numberedMissing"],
        },
        "channels": sorted(channels, key=lambda c: (c["country"], c["name"], c["entries"])),
    }
    with open(output, "w", encoding="utf-8", newline="\n") as f:
        json.dump(result, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write("\n")


def main():
    folder, output = sys.argv[1], sys.argv[2]
    references = sys.argv[3] if len(sys.argv) > 3 else os.path.join(folder, "channels.json")
    if os.environ.get("PYTHONHASHSEED") != "0":
        # -I would ignore the seed: -s and -P keep the user's packages and
        # the current folder out, as -I does.
        env = dict(os.environ, PYTHONHASHSEED="0")
        command = [sys.executable, "-s", "-P", os.path.abspath(__file__), folder, output, references]
        return subprocess.run(command, env=env).returncode
    run(folder, output, references)
    return 0


if __name__ == "__main__":
    sys.exit(main())
