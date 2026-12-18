#!/usr/bin/env python3
"""Coverage audit for the question bank.

Reports, per syllabus chapter and per question type, how many questions the
bundled packs hold, and flags chapters below a floor so authoring can target
the thin ones instead of guessing.

Usage:
  python3 tool/audit_question_coverage.py
  python3 tool/audit_question_coverage.py --floor 8 --json /tmp/coverage.json

Exit code is 0 even when floors are missed: this is a planning report, not a
gate (the pack validator is the gate). Pass --strict to exit 1 on thin
chapters if a future gate wants that.
"""
from __future__ import annotations

import argparse
import collections
import json
import sys
from pathlib import Path


def find_root() -> Path:
    for candidate in [Path.cwd(), *Path.cwd().parents]:
        if (candidate / "assets" / "question_bank").is_dir():
            return candidate
    return Path.cwd()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--floor", type=int, default=8,
                    help="minimum questions per chapter (default 8)")
    ap.add_argument("--json", default=None, help="write the full report as JSON")
    ap.add_argument("--strict", action="store_true",
                    help="exit 1 when any chapter is below the floor")
    ap.add_argument(
        "--require-types",
        default="MCQ_SINGLE,MCQ_MULTI,NUM_INT,NUM_DECIMAL,"
                "MATRIX_MATCH,ASSERTION_REASON,PARAGRAPH",
        help="comma-separated question types every chapter should hold "
             "(empty disables the check)",
    )
    ap.add_argument("--strict-types", action="store_true",
                    help="exit 1 when any chapter misses a required type")
    ap.add_argument(
        "--topic-floor",
        type=int,
        default=0,
        help="minimum questions per topic slug within a chapter "
             "(0 disables; the bank target is a uniform floor per topic)",
    )
    ap.add_argument("--strict-topics", action="store_true",
                    help="exit 1 when any topic is below --topic-floor")
    args = ap.parse_args()

    root = find_root()
    pack_dir = root / "assets" / "question_bank"
    seed = json.loads((root / "assets" / "syllabus_seed.json")
                      .read_text(encoding="utf-8"))
    chapters = {
        item["id"]: item
        for item in seed.get("items", [])
        if isinstance(item, dict) and isinstance(item.get("id"), str)
    }

    per_chapter = collections.Counter()
    per_chapter_type = collections.defaultdict(collections.Counter)
    per_chapter_exam = collections.defaultdict(collections.Counter)
    per_chapter_topic = collections.defaultdict(collections.Counter)
    per_chapter_diagram = collections.Counter()
    authored = collections.Counter()
    total = 0
    for pack_path in sorted(pack_dir.glob("*.json")):
        pack = json.loads(pack_path.read_text(encoding="utf-8"))
        questions = pack if isinstance(pack, list) else pack.get("questions", [])
        for q in questions:
            if not isinstance(q, dict):
                continue
            total += 1
            ch = q.get("chapterId")
            if not isinstance(ch, str):
                continue
            per_chapter[ch] += 1
            per_chapter_type[ch][q.get("type", "?")] += 1
            per_chapter_exam[ch][q.get("exam", "?")] += 1
            topic = q.get("topicId")
            if isinstance(topic, str) and topic:
                per_chapter_topic[ch][topic] += 1
            stem = q.get("stemJson")
            if isinstance(stem, dict) and stem.get("image"):
                per_chapter_diagram[ch] += 1
            if q.get("source") == "original":
                authored[ch] += 1

    required = [t.strip() for t in args.require_types.split(",") if t.strip()]
    missing_types = {
        ch: [t for t in required if per_chapter_type[ch][t] == 0]
        for ch in chapters
    }
    fully_covered = sum(1 for ch in chapters if not missing_types[ch])

    thin = sorted(
        (ch for ch in chapters if per_chapter[ch] < args.floor),
        key=lambda ch: (per_chapter[ch], ch),
    )
    no_topic = [ch for ch in chapters if not per_chapter_topic[ch]]

    print(f"chapters: {len(chapters)}, questions: {total}")
    print(f"floor: {args.floor} per chapter")
    print(f"below floor: {len(thin)}")
    print(f"single-type chapters: "
          f"{sum(1 for ch in chapters if len(per_chapter_type[ch]) <= 1)}")
    print(f"no-topic chapters: {len(no_topic)}")
    print(f"diagram questions: {sum(per_chapter_diagram.values())} "
          f"in {len(per_chapter_diagram)} chapters")
    all_topics = collections.Counter()
    for counts in per_chapter_topic.values():
        all_topics.update(counts)
    thin_topic_chapters = [
        ch for ch in chapters if len(per_chapter_topic[ch]) < 2
    ]
    print(f"distinct topics: {len(all_topics)} "
          f"(chapters with <2 topics: {len(thin_topic_chapters)})")
    thin_topics = (
        [t for t, n in all_topics.items() if n < args.topic_floor]
        if args.topic_floor > 0
        else []
    )
    if args.topic_floor > 0:
        print(f"topics below the {args.topic_floor}-question floor: "
              f"{len(thin_topics)} of {len(all_topics)}")
    if args.json is None:
        print("thinnest topics:")
        for topic, n in all_topics.most_common()[-10:][::-1]:
            print(f"  {n:4d}  {topic}")
    if required:
        print(f"all {len(required)} types present: {fully_covered}/{len(chapters)} chapters")
        gap = collections.Counter(
            t for ch in chapters for t in missing_types[ch]
        )
        for t, n in gap.most_common():
            print(f"  missing {t}: {n} chapters")
    print()
    print("thinnest first:")
    for ch in thin[:40]:
        title = chapters[ch].get("title", ch)
        types = dict(per_chapter_type[ch])
        print(f"  {per_chapter[ch]:4d}  {ch:38s} {title[:46]:46s} "
              f"authored={authored[ch]:3d} types={types}")

    if args.json:
        report = {
            "total": total,
            "floor": args.floor,
            "chapters": {
                ch: {
                    "title": chapters[ch].get("title", ch),
                    "count": per_chapter[ch],
                    "authored": authored[ch],
                    "by_type": dict(per_chapter_type[ch]),
                    "by_exam": dict(per_chapter_exam[ch]),
                    "topics": dict(per_chapter_topic[ch]),
                    "diagram_questions": per_chapter_diagram[ch],
                    "missing_types": missing_types[ch],
                }
                for ch in chapters
            },
        }
        Path(args.json).write_text(
            json.dumps(report, indent=2, sort_keys=True) + "\n",
            encoding="utf-8",
        )
        print(f"\nwrote {args.json}")

    if args.strict and thin:
        return 1
    if args.strict_types and required and fully_covered < len(chapters):
        return 1
    if args.strict_topics and thin_topics:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
