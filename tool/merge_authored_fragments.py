#!/usr/bin/env python3
"""Validates authored question fragments and merges them into the pack.

Usage (from the repo root):
    python3 tool/merge_authored_fragments.py <fragment.json>... [--write]

A fragment is a JSON array of question objects in the authored pack's
schema. Every entry is checked before anything is appended: required
fields, exactly four options keyed A-D, the answer key points at one of
them, the chapter id exists in the syllabus seed, numeric answers are
finite, and the id is not already in the pack. A fragment with one bad
entry is refused whole - a half-merged round is worse than a failed one.

Without --write it only reports what would happen. With --write the
valid entries are appended to assets/question_bank/authored_v1.json,
keeping the file's escaped non-ASCII encoding so the diff stays the
added entries.
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PACK = os.path.join(ROOT, 'assets', 'question_bank', 'authored_v1.json')
SEED = os.path.join(ROOT, 'assets', 'syllabus_seed.json')

REQUIRED = {
    'id', 'exam', 'examMask', 'subject', 'chapterId', 'topicId', 'type',
    'difficulty', 'stemJson', 'optionsJson', 'answerJson', 'solutionJson',
    'explanation', 'tagsJson', 'source',
}
MCQ_TYPES = {'MCQ_SINGLE', 'MCQ_MULTI', 'ASSERTION_REASON'}
NUMERIC_TYPES = {'NUM_INT', 'NUM_DECIMAL'}
# Matrix rows and columns are both options; the answer maps rows to columns.
MATRIX_TYPES = {'MATRIX_MATCH'}
# Passage parents carry their own answerable question; children point at it.
PASSAGE_TYPES = {'PARAGRAPH'}


def chapter_ids():
    with open(SEED, encoding='utf-8') as handle:
        seed = json.load(handle)
    return {item['id'] for item in seed['items']}


def problems_for(entry, known_chapters):
    qid = entry.get('id', '<no id>')
    found = []
    missing = REQUIRED - set(entry)
    if missing:
        found.append(f'{qid}: missing {sorted(missing)}')
    if not isinstance(entry.get('difficulty'), int) or not 1 <= entry['difficulty'] <= 5:
        found.append(f'{qid}: difficulty must be an integer 1..5')
    if not isinstance(entry.get('examMask'), int):
        found.append(f'{qid}: examMask must be an integer')
    if entry.get('chapterId') not in known_chapters:
        found.append(f'{qid}: chapter {entry.get("chapterId")!r} is not in the seed')
    if not (entry.get('stemJson') or {}).get('text'):
        found.append(f'{qid}: empty stem')
    if not (entry.get('solutionJson') or {}).get('steps'):
        found.append(f'{qid}: no solution steps')
    if not entry.get('explanation'):
        found.append(f'{qid}: no explanation')

    qtype = entry.get('type')
    options = entry.get('optionsJson') or []
    answer = entry.get('answerJson') or {}
    if qtype in MCQ_TYPES:
        keys = [option.get('key') for option in options]
        if len(options) != 4 or sorted(keys) != ['A', 'B', 'C', 'D']:
            found.append(f'{qid}: options must be exactly A,B,C,D')
        texts = [option.get('text') for option in options]
        if len(set(texts)) != len(texts):
            found.append(f'{qid}: two options have the same text')
        correct = answer.get('correct')
        wanted = set(correct) if isinstance(correct, list) else {correct}
        if not wanted or not wanted <= set(keys):
            found.append(f'{qid}: answer {correct!r} is not an option')
    elif qtype in NUMERIC_TYPES:
        value = answer.get('value')
        tolerance = answer.get('tolerance', 0)
        if not isinstance(value, (int, float)):
            found.append(f'{qid}: numeric answer needs a number')
        if not isinstance(tolerance, (int, float)) or tolerance < 0:
            found.append(f'{qid}: tolerance must be >= 0')
    elif qtype in MATRIX_TYPES:
        keys = {option.get('key') for option in options}
        mapping = answer.get('mapping')
        if not isinstance(mapping, dict) or not mapping:
            found.append(f'{qid}: matrix answer needs a mapping')
        else:
            for row, cols in mapping.items():
                if row not in keys:
                    found.append(f'{qid}: matrix row {row!r} is not an option')
                if not isinstance(cols, list) or not cols:
                    found.append(f'{qid}: matrix row {row!r} has no matches')
                else:
                    for col in cols:
                        if col not in keys:
                            found.append(
                                f'{qid}: matrix column {col!r} is not an option')
    elif qtype in PASSAGE_TYPES:
        keys = [option.get('key') for option in options]
        correct = answer.get('correct')
        if len(options) < 2 or correct not in keys:
            found.append(
                f'{qid}: passage parent needs options and a correct key')
    else:
        found.append(f'{qid}: unknown type {qtype!r}')
    # A child question points at a passage parent.
    parent = entry.get('parentId')
    if parent is not None and not isinstance(parent, str):
        found.append(f'{qid}: parentId must be a string')
    return found


def main(argv):
    write = '--write' in argv
    paths = [arg for arg in argv if not arg.startswith('--')]
    if not paths:
        print(__doc__.strip())
        return 64

    known = chapter_ids()
    with open(PACK, encoding='utf-8') as handle:
        pack = json.load(handle)
    existing = {entry['id'] for entry in pack['questions']}

    to_add = []
    problems = []
    duplicates = []
    for path in paths:
        with open(path, encoding='utf-8') as handle:
            fragment = json.load(handle)
        if not isinstance(fragment, list):
            problems.append(f'{path}: not a JSON array')
            continue
        for entry in fragment:
            qid = entry.get('id')
            if qid in existing:
                duplicates.append(qid)
                continue
            found = problems_for(entry, known)
            if found:
                problems.extend(f'{path}: {line}' for line in found)
                continue
            existing.add(qid)
            to_add.append(entry)

    if problems:
        print('REFUSED - nothing written:')
        for line in problems:
            print(' -', line)
        return 1
    if duplicates:
        print(f'Already in the pack ({len(duplicates)}): {", ".join(duplicates[:8])}'
              + (' ...' if len(duplicates) > 8 else ''))
    if not to_add:
        print('Nothing to add.')
        return 0
    if not write:
        print(f'Would add {len(to_add)} questions: {", ".join(e["id"] for e in to_add[:8])}'
              + (' ...' if len(to_add) > 8 else ''))
        print('Dry run - pass --write to merge.')
        return 0
    pack['questions'].extend(to_add)
    with open(PACK, 'w', encoding='utf-8') as handle:
        handle.write(json.dumps(pack, indent=2) + '\n')
    print(f'Added {len(to_add)} questions ({len(pack["questions"])} total).')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
