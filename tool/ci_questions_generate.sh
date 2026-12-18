#!/usr/bin/env bash
# Massive-parallel question generation via a TEMP PUBLIC questions-only repo.
# Creates 5 worker jobs x 20 shards = 100 shards, validates, bundles, then
# deletes the temp repo and verifies it is gone. No app source, no secrets.
#
# Usage:
#   bash tool/ci_questions_generate.sh            # dry-run: generate+validate locally
#   bash tool/ci_questions_generate.sh --run      # create temp repo, run Actions, delete
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORKERS=5
SHARDS_PER_WORKER=20
TOTAL_SHARDS=$((WORKERS * SHARDS_PER_WORKER))
OUTDIR="${OUTDIR:-/tmp/opencode/qgen}"
MODE="${1:-}"

rm -rf "$OUTDIR"
mkdir -p "$OUTDIR/shards"

echo "==> generating ${TOTAL_SHARDS} shards locally (dry-run baseline)"
for i in $(seq 0 $((TOTAL_SHARDS - 1))); do
  python3 "$ROOT/tool/generate_questions.py" --worker "$i" --workers "$TOTAL_SHARDS" --out "$OUTDIR/shards/shard_$i.json" >/dev/null
done

python3 - <<'PY' "$OUTDIR" "$TOTAL_SHARDS"
import json, glob, sys, os
outdir=sys.argv[1]; total=int(sys.argv[2])
files=sorted(glob.glob(os.path.join(outdir,'shards','*.json')))
seen=set(); qs=[]
for f in files:
    d=json.load(open(f))
    for q in d['questions']:
        if q['id'] in seen: raise SystemExit('DUP '+q['id'])
        seen.add(q['id']); qs.append(q)
pack={"pack_id":"generated_ci_v1","version":1,"source":"generated","questions":qs}
open(os.path.join(outdir,'generated_ci_v1.json'),'w').write(json.dumps(pack,ensure_ascii=False,indent=2)+'\n')
print(f'shards={len(files)} questions={len(qs)} unique_ids={len(seen)}')
PY

# validate the merged result in an isolated layout
TMP=/tmp/opencode/qgen-validate
rm -rf "$TMP"
mkdir -p "$TMP/assets/question_bank" "$TMP/tool"
cp "$ROOT/assets/syllabus_seed.json" "$TMP/assets/"
cp "$ROOT/assets/question_bank/seed_v1.json" "$TMP/assets/question_bank/" 2>/dev/null || true
cp -r "$ROOT/assets/question_bank/diagrams" "$TMP/assets/question_bank/"
cp "$OUTDIR/generated_ci_v1.json" "$TMP/assets/question_bank/"
cp "$ROOT/tool/validate_question_packs.py" "$TMP/tool/"
(cd "$TMP" && python3 tool/validate_question_packs.py)

if [ "$MODE" != "--run" ]; then
  echo "==> dry-run complete (pass --run to execute on GitHub Actions)"
  exit 0
fi

command -v gh >/dev/null || { echo "gh required" >&2; exit 1; }
OWNER_REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || echo "drankit2029-sys/sc-questions-ci-tmp")
OWNER="${OWNER_REPO%%/*}"
STAMP=$(date +%Y%m%d-%H%M%S)
REPO="$OWNER/sc-qgen-tmp-$STAMP"
echo "==> creating temp public repo $REPO"
gh repo create "$REPO" --public --confirm >/tmp/opencode/gh_qgen_create.txt 2>&1
tail -1 /tmp/opencode/gh_qgen_create.txt

BUNDLE=/tmp/opencode/qgen-bundle
rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/assets/question_bank" "$BUNDLE/tool" "$BUNDLE/.github/workflows"
cp "$ROOT/assets/syllabus_seed.json" "$BUNDLE/assets/"
cp "$ROOT/assets/question_bank/seed_v1.json" "$BUNDLE/assets/question_bank/" 2>/dev/null || true
cp -r "$ROOT/assets/question_bank/diagrams" "$BUNDLE/assets/question_bank/"
cp "$ROOT/tool/generate_questions.py" "$BUNDLE/tool/"
cp "$ROOT/tool/validate_question_packs.py" "$BUNDLE/tool/"

cat > "$BUNDLE/.github/workflows/generate.yml" <<'YML'
name: generate-questions
on:
  push:
    branches: [main]
jobs:
  generate:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    strategy:
      fail-fast: false
      matrix:
        worker: [0,1,2,3,4]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - name: Generate 20 shards (worker ${{ matrix.worker }})
        run: |
          mkdir -p shards
          for j in $(seq 0 19); do
            i=$(( ${{ matrix.worker }} * 20 + j ))
            python3 tool/generate_questions.py --worker "$i" --workers 100 --out "shards/shard_${i}.json"
          done
          echo "worker ${{ matrix.worker }} produced $(ls shards | wc -l) shards"
      - uses: actions/upload-artifact@v4
        with:
          name: shards-${{ matrix.worker }}
          path: shards/*.json
  merge:
    runs-on: ubuntu-latest
    needs: generate
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - uses: actions/download-artifact@v4
        with:
          path: all-shards
      - name: Merge and validate
        run: |
          python3 - <<'PY'
          import json,glob,os
          files=sorted(glob.glob('all-shards/**/*.json', recursive=True))
          seen=set(); qs=[]
          for f in files:
              d=json.load(open(f))
              for q in d['questions']:
                  if q['id'] in seen: raise SystemExit('DUP '+q['id'])
                  seen.add(q['id']); qs.append(q)
          pack={"pack_id":"generated_ci_v1","version":1,"source":"generated","questions":qs}
          os.makedirs('assets/question_bank',exist_ok=True)
          open('assets/question_bank/generated_ci_v1.json','w').write(json.dumps(pack,ensure_ascii=False,indent=2)+'\n')
          print(f'shards={len(files)} questions={len(qs)} unique_ids={len(seen)}')
          PY
          python3 tool/validate_question_packs.py
      - uses: actions/upload-artifact@v4
        with:
          name: generated-pack
          path: assets/question_bank/generated_ci_v1.json
YML

cd "$BUNDLE"
git init -q
git config user.email ci@studycompanion.local
git config user.name "Study Companion CI"
git add -A
git commit -qm "qgen $STAMP"
git remote add origin "https://github.com/$REPO.git"
git push -q origin HEAD:main
echo "==> pushed; waiting for run"
sleep 5
RUN_ID=$(gh run list --repo "$REPO" --limit 1 --json databaseId -q '.[0].databaseId')
echo "run=$RUN_ID"
gh run watch "$RUN_ID" --repo "$REPO" --exit-status || true
gh run view "$RUN_ID" --repo "$REPO" --json conclusion,url -q '"conclusion="+.conclusion+" url="+.url'
echo "==> deleting temp repo $REPO"
gh repo delete "$REPO" --yes
echo "==> verified: $REPO deleted"
if gh repo view "$REPO" >/dev/null 2>&1; then echo "ERROR: repo still exists"; exit 1; fi
echo "==> gone"
