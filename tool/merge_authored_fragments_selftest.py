#!/usr/bin/env python3
"""Self-test for the authored-fragment merge tool.

Runs tool/merge_authored_fragments.py in dry-run mode twice:
  * a fragment whose id is already in the authored pack - it must report
    "Already in the pack" / "Nothing to add." and exit 0;
  * a deliberately broken fragment (bad option key, unknown chapter id,
    duplicate option text) - it must print REFUSED and exit 1.

Prints both outcomes and exits 1 if either is wrong. Stdlib only; runs from
the repository root or from the questions-only CI bundle (where the merge tool
sits under tool/ and this script at the bundle root).
"""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

BASE = Path(__file__).resolve().parent
ROOT = next(
    (c for c in (BASE, BASE.parent) if (c / "assets" / "question_bank").is_dir()),
    Path.cwd(),
)
MERGE = ROOT / "tool" / "merge_authored_fragments.py"
PACK = ROOT / "assets" / "question_bank" / "authored_v1.json"

failures = []


def run(name, fragment):
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / f"{name}.json"
        path.write_text(json.dumps(fragment), encoding="utf-8")
        proc = subprocess.run(
            [sys.executable, str(MERGE), str(path)],
            capture_output=True,
            text=True,
        )
    output = (proc.stdout + proc.stderr).strip()
    print(f"-- {name}: exit {proc.returncode}")
    for line in output.splitlines():
        print(f"   {line}")
    return proc.returncode, output


def check(name, fragment, want_rc, want_text):
    rc, output = run(name, fragment)
    missing = [text for text in want_text if text not in output]
    if rc != want_rc or missing:
        failures.append(
            f"{name}: exit {rc} (want {want_rc}), missing {missing}"
        )


pack = json.loads(PACK.read_text(encoding="utf-8"))
question = next(
    q
    for q in pack["questions"]
    if q.get("type") in {"MCQ_SINGLE", "MCQ_MULTI", "ASSERTION_REASON"}
    and len(q.get("optionsJson") or []) == 4
)

check("already-in-pack", [question], 0, ["Already in the pack", "Nothing to add."])

broken = json.loads(json.dumps(question))
broken["id"] = "selftest_broken_0001"
broken["chapterId"] = "no-such-chapter"
broken["optionsJson"][3]["key"] = "Z"
broken["optionsJson"][1]["text"] = broken["optionsJson"][0]["text"]
check(
    "broken-fragment",
    [broken],
    1,
    [
        "REFUSED",
        "is not in the seed",
        "options must be exactly A,B,C,D",
        "two options have the same text",
    ],
)

if failures:
    for failure in failures:
        print(f"FAIL: {failure}")
    sys.exit(1)
print("OK: merge-tool self-test passed")
