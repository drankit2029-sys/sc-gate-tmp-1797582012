#!/usr/bin/env python3
"""Aggregate blind-panel shard reports into a score table.

Usage:
  aggregate_scores.py <artifacts_dir> [retry_dir ...]

Shard layout (per worker run): out-chunk-<chunk>/shard-<n>.md, where the
first SCORE: match is the scorer's rating. Later dirs override earlier
ones per shard (infrastructure retries). Domains: 3 shards each in order
code, android, ios, permissions, monetization, product (shards 0-17).

Pass rule (CRITIQUE-PIPELINE.md): a domain passes only if EVERY scorer
> 9.5; a round is valid only if all 18 shards produced a score.
"""
import glob
import re
import sys

DOMAINS = {0: "code", 1: "android", 2: "ios", 3: "permissions", 4: "monetization", 5: "product"}


def collect(dirs):
    scores = {}
    for d in dirs:
        for p in glob.glob(d.rstrip("/") + "/out-chunk-*/shard-*.md") + glob.glob(d.rstrip("/") + "/shard-*.md"):
            m = re.search(r"shard-(\d+)\.md", p)
            if not m:
                continue
            n = int(m.group(1))
            s = re.search(r"SCORE: ?([0-9]+(?:\.[0-9]+)?)/10", open(p, errors="ignore").read(), re.I)
            scores[n] = float(s.group(1)) if s else None
    return scores


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(2)
    scores = collect(sys.argv[1:])
    print("| Domain | Scores | Avg | All > 9.5 |")
    print("|---|---|---|---|")
    valid = []
    for d, name in DOMAINS.items():
        vals = [scores.get(3 * d + i) for i in range(3)]
        shown = [v if v is not None else "—" for v in vals]
        nums = [v for v in vals if v is not None]
        avg = round(sum(nums) / len(nums), 2) if nums else "—"
        ok = len(nums) == 3 and all(v > 9.5 for v in nums)
        print(f"| {name} | {' · '.join(str(v) for v in shown)} | {avg} | {ok} |")
        valid += nums
    missing = [n for n in range(18) if scores.get(n) is None]
    if valid:
        print(f"\nvalid: {len(valid)}/18 · min: {min(valid)} · max: {max(valid)} · avg: {round(sum(valid)/len(valid),2)}")
    if missing:
        print(f"INVALID ROUND - missing shards: {missing} (quorum = all 18)")
    else:
        print("quorum: complete")


if __name__ == "__main__":
    main()
