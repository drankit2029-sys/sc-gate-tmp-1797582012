#!/usr/bin/env python3
"""Deterministically generate parameterized question-bank shards.

Designed for massive parallelism: 5 workers x 20 shards = 100 independent
jobs, each emitting a disjoint, id-stable shard that passes
validate_question_packs.py. No LLM, no network, no secrets.

Usage:
  python3 tool/generate_questions.py --worker 0 --workers 5 --out /tmp/shard.json
  python3 tool/generate_questions.py --all --out /tmp/all.json
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
from dataclasses import dataclass
from typing import Any

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _canon(text: str) -> str:
    return " ".join(text.lower().split())


def _hash(text: str) -> str:
    return hashlib.sha256(_canon(text).encode()).hexdigest()[:8]


def _q(
    *,
    qid: str,
    exam: str,
    exam_mask: int,
    subject: str,
    chapter: str,
    topic: str,
    qtype: str,
    difficulty: int,
    stem: str,
    options: list[str] | None,
    answer: Any,
    steps: list[str],
    explanation: str,
    tags: list[str],
    template_id: str,
) -> dict:
    ans: dict[str, Any]
    if qtype in ("NUM_INT", "NUM_DECIMAL"):
        value: Any = answer
        tolerance = 0
        if isinstance(answer, tuple):
            value, tolerance = answer
        if qtype == "NUM_INT":
            ans = {"value": int(value), "tolerance": tolerance}
        else:
            # A decimal key needs a real tolerance: exact float comparison
            # would reject a correct value entered to fewer decimals.
            ans = {"value": float(value),
                   "tolerance": tolerance if tolerance else 0.05}
        opts = None
    elif qtype == "MATRIX_MATCH":
        # Matrix rows and columns are both options: no rotation, and the
        # answer is already a {row: [columns]} mapping.
        assert options, "matrix needs options"
        ans = answer
        opts = [
            o if isinstance(o, dict) else {"key": chr(65 + i), "text": str(o)}
            for i, o in enumerate(options)
        ]
    else:
        keys = ["A", "B", "C", "D"]
        assert options and len(options) == 4
        # Rotate options deterministically by id so the correct key is not
        # always "A" in the bundled pack (display also rotates at runtime).
        # ASSERTION_REASON uses the exam's fixed four-option template, so
        # its order must never rotate; the others rotate by id.
        rot = 0 if qtype == "ASSERTION_REASON" else sum(qid.encode()) % 4
        rotated = list(options[rot:]) + list(options[:rot])
        if isinstance(answer, (list, tuple)):
            ans = {
                "correct": sorted(
                    keys[rotated.index(str(options[keys.index(k)]))]
                    for k in answer
                )
            }
        else:
            correct_text = str(options[keys.index(str(answer))])
            ans = {"correct": keys[rotated.index(correct_text)]}
        opts = [{"key": k, "text": str(t)} for k, t in zip(keys, rotated)]
    return {
        "id": qid,
        "exam": exam,
        "examMask": exam_mask,
        "subject": subject,
        "chapterId": chapter,
        "topicId": topic,
        "type": qtype,
        "difficulty": difficulty,
        "stemJson": {"text": stem, "canonical": _canon(stem)},
        "optionsJson": opts,
        "answerJson": ans,
        "solutionJson": {"steps": steps},
        "explanation": explanation,
        "tagsJson": ["generated"] + tags,
        "source": "generated",
        "isParametric": True,
        "templateId": template_id,
        "canonicalHash": _hash(stem),
        "status": "published",
    }


def _fmt(value: int | float | str) -> str:
    """Canonical display text: 1.0 and 1 are the same option, so print 1."""
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value)


def _mcq(opts: list[int | float | str], correct: int | float | str) -> tuple[list[str], str]:
    """Build 4 string options containing correct; return (options, key)."""
    seen: set[str] = set()
    out: list[str] = []
    for v in opts:
        s = _fmt(v)
        if s in seen:
            continue
        seen.add(s)
        out.append(s)
    correct_s = _fmt(correct)
    assert correct_s in out, (correct_s, out)
    # pad with deterministic distinct distractors if collisions happened
    pad = 1
    while len(out) < 4:
        # try offsets around the correct numeric value when possible
        candidate = None
        try:
            c = float(correct)
            candidate = _fmt(c + pad) if pad % 2 == 1 else _fmt(c - pad // 2)
        except Exception:
            candidate = f"{correct}_{pad}"
        if candidate not in seen:
            seen.add(candidate)
            out.append(candidate)
        pad += 1
    out = out[:4]
    # ensure correct still present (it is)
    keys = ["A", "B", "C", "D"]
    return out, keys[out.index(correct_s)]


# ---------------------------------------------------------------------------
# Template families (each yields a list of questions)
# ---------------------------------------------------------------------------

def tpl_math_ap_nth() -> list[dict]:
    """Arithmetic progression nth term: a + (n-1)d."""
    out = []
    tid = "tpl_math_ap_nth"
    n = 0
    for a in range(-10, 25):
        for d in range(-9, 10):
            if d == 0: continue
            for k in (5, 7, 8, 10, 12, 15, 20):
                n += 1
                ans = a + (k - 1) * d
                opts, key = _mcq([ans, ans + d, ans - d, a + k * d], ans)
                out.append(_q(
                    qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                    chapter="math-08-sequence-and-series", topic="arithmetic-progression",
                    qtype="MCQ_SINGLE", difficulty=1,
                    stem=f"For an AP with first term {a} and common difference {d}, the {k}th term is:",
                    options=opts, answer=key,
                    steps=[f"a_k = a + (k-1)d = {a} + ({k}-1)*{d}.", f"a_{k} = {ans}."],
                    explanation=f"Use a_k = a + (k-1)d = {a} + ({k}-1)*{d} = {ans}.",
                    tags=["ap", "sequences"], template_id=tid,
                ))
    return out


def tpl_math_ap_sum() -> list[dict]:
    out = []
    tid = "tpl_math_ap_sum"
    n = 0
    for a in range(-5, 15):
        for d in range(-6, 8):
            if d == 0: continue
            for k in (5, 8, 10, 12, 15, 20):
                n += 1
                ans = k * (2 * a + (k - 1) * d) // 2
                opts, key = _mcq([ans, ans + k, ans - k, k * (a + (k - 1) * d) // 2], ans)
                out.append(_q(
                    qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                    chapter="math-08-sequence-and-series", topic="arithmetic-progression",
                    qtype="MCQ_SINGLE", difficulty=2,
                    stem=f"The sum of the first {k} terms of an AP with first term {a} and common difference {d} is:",
                    options=opts, answer=key,
                    steps=[f"S_k = k/2 [2a + (k-1)d] = {k}/2 [2*{a} + ({k}-1)*{d}].", f"S_{k} = {ans}."],
                    explanation=f"S_k = k/2 [2a + (k-1)d] gives {ans}.",
                    tags=["ap", "series-sum"], template_id=tid,
                ))
    return out


def tpl_math_gp_nth() -> list[dict]:
    out = []
    tid = "tpl_math_gp_nth"
    n = 0
    for a in (1, 2, 3, 4, 5, 6):
        for r in (2, 3, 4, 5):
            for k in (3, 4, 5, 6, 7):
                n += 1
                ans = a * (r ** (k - 1))
                opts, key = _mcq([ans, a * (r ** k), a * (r ** (k - 2)), ans + a], ans)
                out.append(_q(
                    qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                    chapter="math-08-sequence-and-series", topic="geometric-progression",
                    qtype="MCQ_SINGLE", difficulty=1,
                    stem=f"For a GP with first term {a} and common ratio {r}, the {k}th term is:",
                    options=opts, answer=key,
                    steps=[f"a_k = a*r^(k-1) = {a}*{r}^({k-1}).", f"a_{k} = {ans}."],
                    explanation=f"a_k = a*r^(k-1) = {ans}.",
                    tags=["gp", "sequences"], template_id=tid,
                ))
    return out


def tpl_math_quadratic_roots_sum() -> list[dict]:
    out = []
    tid = "tpl_math_quadratic_roots_sum"
    n = 0
    for b in range(-12, 13):
        if b == 0:
            continue
        for c in range(-12, 13):
            n += 1
            ans = -b  # for x^2 + b x + c
            opts, key = _mcq([ans, b, c, -c], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                chapter="math-04-complex-numbers-and-quadratic-equations", topic="quadratic-equations",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"For the equation x^2 + ({b})x + ({c}) = 0, the sum of the roots is:",
                options=opts, answer=key,
                steps=["For x^2 + bx + c = 0, sum of roots = -b (Vieta).", f"Sum = -({b}) = {ans}."],
                explanation=f"By Vieta's formula the sum of roots is -b = {ans}.",
                tags=["quadratic", "vieta"], template_id=tid,
            ))
    return out


def tpl_math_quadratic_roots_product() -> list[dict]:
    out = []
    tid = "tpl_math_quadratic_roots_product"
    n = 0
    for b in range(-10, 11):
        for c in range(-6, 7):
            if c == 0:
                continue
            n += 1
            ans = c
            opts, key = _mcq([ans, -c, b, -b], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                chapter="math-04-complex-numbers-and-quadratic-equations", topic="quadratic-equations",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"For the equation x^2 + ({b})x + ({c}) = 0, the product of the roots is:",
                options=opts, answer=key,
                steps=["For x^2 + bx + c = 0, product of roots = c (Vieta).", f"Product = {ans}."],
                explanation=f"By Vieta's formula the product of roots is c = {ans}.",
                tags=["quadratic", "vieta"], template_id=tid,
            ))
    return out


def tpl_phy_ohms_law() -> list[dict]:
    out = []
    tid = "tpl_phy_ohms_law"
    n = 0
    for v in range(2, 31, 2):
        for r in range(1, 16):
            n += 1
            i = v / r
            if abs(i - round(i)) > 1e-9:
                continue
            i = int(round(i))
            opts, key = _mcq([i, i + 1, max(i - 1, 0), v * r], i)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-17-current-electricity", topic="ohms-law",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A resistor of {r} ohm is connected across a {v} V battery. The current through it is:",
                options=opts, answer=key,
                steps=[f"By Ohm's law, I = V/R = {v}/{r}.", f"I = {i} A."],
                explanation=f"I = V/R = {v}/{r} = {i} A.",
                tags=["ohms-law", "current-electricity"], template_id=tid,
            ))
    return out


def tpl_phy_power_electric() -> list[dict]:
    out = []
    tid = "tpl_phy_power_electric"
    n = 0
    for v in range(2, 25, 2):
        for i in range(1, 12):
            n += 1
            p = v * i
            opts, key = _mcq([p, p + v, p - i, v + i], p)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-17-current-electricity", topic="electric-power",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"An appliance draws {i} A current at {v} V. The power consumed is:",
                options=opts, answer=key,
                steps=[f"P = V*I = {v}*{i}.", f"P = {p} W."],
                explanation=f"P = V*I = {p} W.",
                tags=["electric-power"], template_id=tid,
            ))
    return out


def tpl_chem_moles() -> list[dict]:
    out = []
    tid = "tpl_chem_moles_mass"
    n = 0
    # moles = mass/molar mass
    cases = [
        ("water (H2O)", 18, "chem-01-some-basic-concepts-of-chemistry"),
        ("carbon dioxide (CO2)", 44, "chem-01-some-basic-concepts-of-chemistry"),
        ("sodium chloride (NaCl)", 58, "chem-01-some-basic-concepts-of-chemistry"),
        ("glucose (C6H12O6)", 180, "chem-01-some-basic-concepts-of-chemistry"),
    ]
    for name, mm, chap in cases:
        for moles in (1, 2, 3, 5):
            mass = moles * mm
            n += 1
            opts, key = _mcq([mass, mass + mm, mass - mm, moles * mm * 2], mass)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
                chapter=chap, topic="mole-concept",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The mass of {moles} mol of {name} (molar mass {mm} g/mol) is:",
                options=opts, answer=key,
                steps=[f"mass = moles * molar mass = {moles} * {mm} g.", f"mass = {mass} g."],
                explanation=f"mass = {moles}*{mm} = {mass} g.",
                tags=["mole-concept"], template_id=tid,
            ))
    return out


def tpl_chem_ph_strong_acid() -> list[dict]:
    out = []
    tid = "tpl_chem_ph_strong_acid"
    n = 0
    for exp in range(1, 8):
        conc = 10 ** (-exp)
        # At 1e-7 M water autoionization is no longer negligible: solve
        # [H+]^2 - C[H+] - Kw = 0 instead of claiming pH 7 (r89 panel).
        h = (conc + math.sqrt(conc * conc + 4e-14)) / 2
        ph = round(-math.log10(h), 1) if exp >= 7 else exp
        n += 1
        opts, key = _mcq([ph, exp - 1, exp + 1, 7], ph)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
            chapter="chem-06-equilibrium", topic="ph",
            qtype="MCQ_SINGLE", difficulty=1,
            stem=f"The pH of a {conc:g} M HCl solution at 298 K is:",
            options=opts, answer=key,
            steps=[f"HCl is a strong acid, so [H+] = {conc:g} M from the acid"
                   + (" plus water autoionization (Kw = 1e-14), giving [H+] = "
                      f"{h:.2e} M." if exp >= 7 else "."),
                   f"pH = -log10([H+]) = {ph}."],
            explanation=f"pH = -log10[H+] = {ph}.",
            tags=["ph", "equilibrium"], template_id=tid,
        ))
    return out


def tpl_bio_chromosome_number() -> list[dict]:
    out = []
    tid = "tpl_bio_chromosome_number"
    # (organism, 2n, chapter)
    orgs = [
        ("human", 46, "bio-24-molecular-basis-of-inheritance"),
        ("onion", 16, "bio-08-cell-the-unit-of-life"),
        ("rice", 24, "bio-08-cell-the-unit-of-life"),
        ("maize", 20, "bio-08-cell-the-unit-of-life"),
        ("pea", 14, "bio-23-principles-of-inheritance-and-variation"),
        ("fruit fly (Drosophila)", 8, "bio-23-principles-of-inheritance-and-variation"),
        ("housefly", 12, "bio-08-cell-the-unit-of-life"),
        ("potato", 48, "bio-08-cell-the-unit-of-life"),
    ]
    n = 0
    for name, dip, chap in orgs:
        hap = dip // 2
        n += 1
        opts, key = _mcq([hap, dip, hap + 2, dip - 2], hap)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="BOTANY",
            chapter=chap, topic="chromosome-number",
            qtype="MCQ_SINGLE", difficulty=1,
            stem=f"The haploid (n) chromosome number in {name} (2n = {dip}) is:",
            options=opts, answer=key,
            steps=[f"Diploid number 2n = {dip}.", f"Haploid number n = 2n/2 = {hap}."],
            explanation=f"n = {dip}/2 = {hap}.",
            tags=["chromosome-number"], template_id=tid,
        ))
    return out


def tpl_math_derivative_power() -> list[dict]:
    out = []
    tid = "tpl_math_derivative_power"
    n = 0
    for pwr in range(2, 10):
        for x in range(1, 11):
            n += 1
            ans = pwr * (x ** (pwr - 1))
            opts, key = _mcq([ans, (pwr - 1) * (x ** (pwr - 1)), pwr * (x ** pwr), x ** (pwr - 1)], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                chapter="math-12-limits-and-derivatives", topic="derivatives",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The value of d/dx (x^{pwr}) at x = {x} is:",
                options=opts, answer=key,
                steps=[f"d/dx (x^{pwr}) = {pwr}*x^{pwr-1}.", f"At x = {x}, value = {pwr}*{x}^{pwr-1} = {ans}."],
                explanation=f"Derivative is {pwr}x^{pwr-1}; at x={x} this is {ans}.",
                tags=["derivatives", "power-rule"], template_id=tid,
            ))
    return out


def tpl_math_integral_power() -> list[dict]:
    out = []
    tid = "tpl_math_integral_power"
    n = 0
    for pwr in range(1, 8):
        for a in range(0, 6):
            for b in range(a + 1, a + 10):
                n += 1
                # integral_a^b x^pwr dx = (b^(pwr+1) - a^(pwr+1)) / (pwr+1)
                num = (b ** (pwr + 1) - a ** (pwr + 1))
                den = pwr + 1
                if num % den != 0:
                    continue
                ans = num // den
                opts, key = _mcq([ans, ans + b, ans - a if ans - a != ans else ans + 1, (b ** pwr) - (a ** pwr)], ans)
                out.append(_q(
                    qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                    chapter="math-21-integrals", topic="definite-integrals",
                    qtype="NUM_INT", difficulty=2,
                    stem=f"The value of the definite integral of x^{pwr} from x = {a} to x = {b} is:",
                    options=None, answer=ans,
                    steps=[
                        f"Integral x^{pwr} dx = x^{pwr+1}/{pwr+1}.",
                        f"Evaluate from {a} to {b}: ({b}^{pwr+1} - {a}^{pwr+1})/{pwr+1} = {num}/{den} = {ans}.",
                    ],
                    explanation=f"Definite integral gives {ans}.",
                    tags=["integrals", "definite-integral"], template_id=tid,
                ))
    return out


def tpl_math_ncr() -> list[dict]:
    out = []
    tid = "tpl_math_ncr"
    n = 0
    for nn in range(3, 13):
        for r in range(1, min(nn, 7)):
            n += 1
            ans = math.comb(nn, r)
            opts, key = _mcq([ans, math.comb(nn, r - 1), math.perm(nn, r), ans + nn], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                chapter="math-06-permutations-and-combinations", topic="combinations",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The value of C({nn}, {r}) is:",
                options=opts, answer=key,
                steps=[f"C({nn},{r}) = {nn}! / ({r}! * {nn-r}!).", f"C({nn},{r}) = {ans}."],
                explanation=f"C({nn},{r}) = {ans}.",
                tags=["combinations", "ncr"], template_id=tid,
            ))
    return out


def tpl_math_determinant_2x2() -> list[dict]:
    out = []
    tid = "tpl_math_det2x2"
    n = 0
    for a in range(-3, 4):
        for b in range(-3, 4):
            for c in range(-3, 4):
                for d in range(-3, 4):
                    if (a, b, c, d) == (0, 0, 0, 0):
                        continue
                    # keep small set to avoid explosion
                    if abs(a) + abs(b) + abs(c) + abs(d) > 8:
                        continue
                    n += 1
                    ans = a * d - b * c
                    opts, key = _mcq([ans, a * d + b * c, a * c - b * d, -ans], ans)
                    out.append(_q(
                        qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                        chapter="math-18-determinants", topic="determinant",
                        qtype="MCQ_SINGLE", difficulty=1,
                        stem=f"The value of the determinant |{a} {b}; {c} {d}| is:",
                        options=opts, answer=key,
                        steps=[f"Determinant = a*d - b*c = ({a})*({d}) - ({b})*({c}).", f"= {a*d} - {b*c} = {ans}."],
                        explanation=f"ad - bc = {ans}.",
                        tags=["determinant"], template_id=tid,
                    ))
    return out


def tpl_phy_kinetic_energy() -> list[dict]:
    out = []
    tid = "tpl_phy_kinetic_energy"
    n = 0
    for m in range(1, 16):
        for v in range(1, 16):
            n += 1
            # Exact half: integer division truncated x.5 to x and shipped
            # 64 wrong answers (r89 panel).
            half = m * v * v
            value = half / 2
            ans = int(value) if value == int(value) else value
            opts, key = _mcq([ans, m * v * v, m * v, value * 2], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-05-work-energy-and-power", topic="kinetic-energy",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A body of mass {m} kg moving at {v} m/s has kinetic energy:",
                options=opts, answer=key,
                steps=[f"KE = (1/2) m v^2 = (1/2)*{m}*{v}^2.", f"KE = {ans} J."],
                explanation=f"KE = (1/2)*{m}*{v*v} = {ans} J.",
                tags=["kinetic-energy", "work-energy"], template_id=tid,
            ))
    return out


def tpl_phy_potential_energy() -> list[dict]:
    out = []
    tid = "tpl_phy_potential_energy"
    n = 0
    for m in (1, 2, 5, 10):
        for h in range(1, 21):
            n += 1
            g = 10
            ans = m * g * h
            opts, key = _mcq([ans, m * h, ans // 2, ans + m * g], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-05-work-energy-and-power", topic="potential-energy",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The gravitational potential energy of a {m} kg body at height {h} m (g = 10 m/s^2) is:",
                options=opts, answer=key,
                steps=[f"PE = m*g*h = {m}*10*{h}.", f"PE = {ans} J."],
                explanation=f"PE = mgh = {ans} J.",
                tags=["potential-energy", "work-energy"], template_id=tid,
            ))
    return out


def tpl_phy_wave_speed() -> list[dict]:
    out = []
    tid = "tpl_phy_wave_speed"
    n = 0
    for f in range(50, 1001, 50):
        for lam in range(1, 11):
            n += 1
            v = f * lam
            opts, key = _mcq([v, f + lam, v // 2, v * 2], v)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-14-waves", topic="wave-speed",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A wave has frequency {f} Hz and wavelength {lam} m. Its speed is:",
                options=opts, answer=key,
                steps=[f"v = f * lambda = {f} * {lam}.", f"v = {v} m/s."],
                explanation=f"Wave speed v = f*lambda = {v} m/s.",
                tags=["waves", "wave-speed"], template_id=tid,
            ))
    return out


def tpl_phy_capacitor_charge() -> list[dict]:
    out = []
    tid = "tpl_phy_capacitor_charge"
    n = 0
    for c in range(1, 21):
        for v in range(2, 51, 2):
            n += 1
            q = c * v
            opts, key = _mcq([q, q + c, q - v, c + v], q)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-16-electrostatic-potential-and-capacitance", topic="capacitance",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A capacitor of {c} microfarad is charged to {v} V. The charge stored on it is:",
                options=opts, answer=key,
                steps=[f"Q = C*V = {c} microfarad * {v} V.", f"Q = {q} microcoulomb."],
                explanation=f"Q = CV = {q} microcoulomb.",
                tags=["capacitance", "charge"], template_id=tid,
            ))
    return out


def tpl_chem_molarity() -> list[dict]:
    out = []
    tid = "tpl_chem_molarity"
    n = 0
    for moles in range(1, 21):
        for vol_ml in (100,200,250,400,500,1000,2000,2500):
            vol_l = vol_ml / 1000
            m = moles / vol_l
            if abs(m - round(m)) > 1e-9:
                continue
            m = int(round(m))
            n += 1
            opts, key = _mcq([m, m + 1, max(m - 1, 0), moles * 2], m)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
                chapter="chem-10-solutions", topic="molarity",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The molarity of a solution containing {moles} mol of solute in {vol_ml} mL of solution is:",
                options=opts, answer=key,
                steps=[f"Volume = {vol_ml} mL = {vol_l:g} L.", f"Molarity = moles/volume(L) = {moles}/{vol_l:g} = {m} M."],
                explanation=f"M = {moles}/{vol_l:g} = {m} M.",
                tags=["molarity", "solutions"], template_id=tid,
            ))
    return out


def tpl_chem_atomic_number() -> list[dict]:
    tid = "tpl_chem_atomic_number"
    elements = [
        ("hydrogen", 1, 1), ("helium", 2, 4), ("lithium", 3, 7), ("beryllium", 4, 9),
        ("boron", 5, 11), ("carbon", 6, 12), ("nitrogen", 7, 14), ("oxygen", 8, 16),
        ("fluorine", 9, 19), ("neon", 10, 20), ("sodium", 11, 23), ("magnesium", 12, 24),
        ("aluminium", 13, 27), ("silicon", 14, 28), ("phosphorus", 15, 31), ("sulfur", 16, 32),
        ("chlorine", 17, 35), ("argon", 18, 40), ("potassium", 19, 39), ("calcium", 20, 40),
        ("iron", 26, 56), ("copper", 29, 63), ("zinc", 30, 65), ("silver", 47, 108),
    ]
    out = []
    n = 0
    for name, z, a in elements:
        neutrons = a - z
        n += 1
        opts, key = _mcq([neutrons, z, a, neutrons + 2], neutrons)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
            chapter="chem-02-structure-of-atom", topic="atomic-structure",
            qtype="MCQ_SINGLE", difficulty=1,
            stem=f"An atom of {name} has atomic number {z} and mass number {a}. The number of neutrons is:",
            options=opts, answer=key,
            steps=[f"Neutrons = mass number - atomic number = {a} - {z}.", f"Neutrons = {neutrons}."],
            explanation=f"Neutrons = A - Z = {a} - {z} = {neutrons}.",
            tags=["atomic-structure", "neutrons"], template_id=tid,
        ))
    return out


def tpl_math_sum_n() -> list[dict]:
    out = []
    tid = "tpl_math_sum_n"
    n = 0
    for k in range(5, 601):
        n += 1
        ans = k * (k + 1) // 2
        opts, key = _mcq([ans, ans + k, ans - k, k * k], ans)
        out.append(_q(
            qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
            chapter="math-08-sequence-and-series", topic="series-sum",
            qtype="MCQ_SINGLE", difficulty=1,
            stem=f"The sum of the first {k} natural numbers is:",
            options=opts, answer=key,
            steps=[f"Sum = n(n+1)/2 = {k}*{k+1}/2.", f"Sum = {ans}."],
            explanation=f"Sum of first {k} natural numbers = {k}*{k+1}/2 = {ans}.",
            tags=["series", "natural-numbers"], template_id=tid,
        ))
    return out


def tpl_math_linear_eq() -> list[dict]:
    out = []
    tid = "tpl_math_linear_eq"
    n = 0
    for a in range(1, 13):
        for b in range(-10, 11):
            for x in range(-5, 6):
                c = a * x + b
                n += 1
                opts, key = _mcq([x, x + 1, x - 1, -x], x)
                out.append(_q(
                    qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                    chapter="math-05-linear-inequalities", topic="linear-equations",
                    qtype="NUM_INT", difficulty=1,
                    stem=f"Find the value of x satisfying {a}x + ({b}) = {c}.",
                    options=None, answer=x,
                    steps=[f"{a}x = {c} - ({b}) = {c-b}.", f"x = {c-b}/{a} = {x}."],
                    explanation=f"Solving gives x = {x}.",
                    tags=["linear-equation"], template_id=tid,
                ))
    return out


def tpl_phy_force() -> list[dict]:
    out = []
    tid = "tpl_phy_force"
    n = 0
    for m in range(1, 21):
        for a in range(1, 21):
            n += 1
            ans = m * a
            opts, key = _mcq([ans, m + a, ans + m, max(ans - a, 0)], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-04-laws-of-motion", topic="newtons-second-law",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A force acting on a {m} kg body produces an acceleration of {a} m/s^2. The force is:",
                options=opts, answer=key,
                steps=[f"F = m*a = {m}*{a}.", f"F = {ans} N."],
                explanation=f"F = ma = {ans} N.",
                tags=["newtons-laws", "force"], template_id=tid,
            ))
    return out


def tpl_phy_momentum() -> list[dict]:
    out = []
    tid = "tpl_phy_momentum"
    n = 0
    for m in range(1, 21):
        for v in range(1, 21):
            n += 1
            ans = m * v
            opts, key = _mcq([ans, m + v, ans + m, max(ans - v, 0)], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-04-laws-of-motion", topic="momentum",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The linear momentum of a {m} kg body moving at {v} m/s is:",
                options=opts, answer=key,
                steps=[f"p = m*v = {m}*{v}.", f"p = {ans} kg m/s."],
                explanation=f"p = mv = {ans} kg m/s.",
                tags=["momentum"], template_id=tid,
            ))
    return out


def tpl_phy_period() -> list[dict]:
    out = []
    tid = "tpl_phy_period_freq"
    n = 0
    for f in (2, 4, 5, 10, 20, 25, 50, 100, 200, 500):
        t_ms = 1000 // f
        n += 1
        opts, key = _mcq([t_ms, t_ms * 2, max(t_ms // 2, 1), f], t_ms)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
            chapter="phy-13-oscillations", topic="period-frequency",
            qtype="MCQ_SINGLE", difficulty=1,
            stem=f"A periodic motion has frequency {f} Hz. Its time period in milliseconds is:",
            options=opts, answer=key,
            steps=[f"T = 1/f = 1/{f} s.", f"T = {t_ms} ms."],
            explanation=f"T = 1000/{f} = {t_ms} ms.",
            tags=["oscillations", "period"], template_id=tid,
        ))
    return out


def tpl_chem_electrons() -> list[dict]:
    out = []
    tid = "tpl_chem_electrons_neutral"
    n = 0
    for name, z in [
        ("H",1),("He",2),("Li",3),("Be",4),("B",5),("C",6),("N",7),("O",8),("F",9),("Ne",10),
        ("Na",11),("Mg",12),("Al",13),("Si",14),("P",15),("S",16),("Cl",17),("Ar",18),("K",19),("Ca",20),
        ("Sc",21),("Ti",22),("V",23),("Cr",24),("Mn",25),("Fe",26),("Co",27),("Ni",28),("Cu",29),("Zn",30),
    ]:
        n += 1
        opts, key = _mcq([z, z+1, z-1 if z>1 else 2, 2*z], z)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
            chapter="chem-02-structure-of-atom", topic="atomic-structure",
            qtype="MCQ_SINGLE", difficulty=1,
            stem=f"A neutral atom of {name} has atomic number {z}. The number of electrons is:",
            options=opts, answer=key,
            steps=[f"For a neutral atom, electrons = atomic number.", f"Electrons = {z}."],
            explanation=f"Neutral atom: electrons = Z = {z}.",
            tags=["atomic-structure", "electrons"], template_id=tid,
        ))
    return out


def tpl_math_square() -> list[dict]:
    out=[]; tid="tpl_math_square"; n=0
    for x in range(2, 501):
        n+=1; ans=x*x
        opts,key=_mcq([ans, x*x+x, x*(x-1), ans+2*x], ans)
        out.append(_q(qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
            chapter="math-01-sets", topic="squares", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"The value of {x}^2 is:", options=opts, answer=key,
            steps=[f"{x}^2 = {x}*{x}.", f"= {ans}."],
            explanation=f"{x}^2 = {ans}.", tags=["squares","arithmetic"], template_id=tid))
    return out

def tpl_math_cube() -> list[dict]:
    out=[]; tid="tpl_math_cube"; n=0
    for x in range(2, 81):
        n+=1; ans=x*x*x
        opts,key=_mcq([ans, ans+x*x, ans-x*x, x*x], ans)
        out.append(_q(qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
            chapter="math-01-sets", topic="cubes", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"The value of {x}^3 is:", options=opts, answer=key,
            steps=[f"{x}^3 = {x}*{x}*{x}.", f"= {ans}."],
            explanation=f"{x}^3 = {ans}.", tags=["cubes","arithmetic"], template_id=tid))
    return out

def tpl_math_percentage() -> list[dict]:
    out=[]; tid="tpl_math_percentage"; n=0
    for p in range(5, 101, 5):
        for base in range(20, 401, 20):
            n+=1; ans=(p*base)//100
            opts,key=_mcq([ans, ans+10, max(ans-10,0), base-p], ans)
            out.append(_q(qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
                chapter="math-01-sets", topic="percentage", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"What is {p}% of {base}?", options=opts, answer=key,
                steps=[f"{p}% of {base} = ({p}/100)*{base}.", f"= {ans}."],
                explanation=f"{p}% of {base} = {ans}.", tags=["percentage"], template_id=tid))
    return out

def tpl_phy_work() -> list[dict]:
    out=[]; tid="tpl_phy_work"; n=0
    for F in range(1, 31):
        for d in range(1, 31):
            n+=1; ans=F*d
            opts,key=_mcq([ans, F+d, ans+F, max(ans-d,0)], ans)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-05-work-energy-and-power", topic="work", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A constant force of {F} N moves an object by {d} m in the direction of force. The work done is:",
                options=opts, answer=key,
                steps=[f"W = F*d = {F}*{d}.", f"W = {ans} J."],
                explanation=f"W = F*d = {ans} J.", tags=["work"], template_id=tid))
    return out

def tpl_phy_density() -> list[dict]:
    out=[]; tid="tpl_phy_density"; n=0
    for v in range(1, 21):
        for rho in range(1, 21):
            m=rho*v; n+=1
            opts,key=_mcq([rho, rho+1, max(rho-1,0), m], rho)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-09-mechanical-properties-of-fluids", topic="density", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A body of mass {m} kg occupies a volume of {v} m^3. Its density is:",
                options=opts, answer=key,
                steps=[f"Density = mass/volume = {m}/{v}.", f"Density = {rho} kg/m^3."],
                explanation=f"Density = {m}/{v} = {rho} kg/m^3.", tags=["density","fluids"], template_id=tid))
    return out

def tpl_phy_speed() -> list[dict]:
    out=[]; tid="tpl_phy_speed"; n=0
    for t in range(1, 21):
        for v in range(1, 31):
            d=v*t; n+=1
            opts,key=_mcq([v, v+1, max(v-1,0), d], v)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-02-motion-in-a-straight-line", topic="speed", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A body covers {d} m in {t} s at constant speed. Its speed is:",
                options=opts, answer=key,
                steps=[f"Speed = distance/time = {d}/{t}.", f"Speed = {v} m/s."],
                explanation=f"Speed = {d}/{t} = {v} m/s.", tags=["motion","speed"], template_id=tid))
    return out

def tpl_chem_protons() -> list[dict]:
    out=[]; tid="tpl_chem_protons_neutral"; n=0
    for name,z,a in [
        ("hydrogen",1,1),("helium",2,4),("lithium",3,7),("beryllium",4,9),("boron",5,11),("carbon",6,12),
        ("nitrogen",7,14),("oxygen",8,16),("fluorine",9,19),("neon",10,20),("sodium",11,23),("magnesium",12,24),
        ("aluminium",13,27),("silicon",14,28),("phosphorus",15,31),("sulfur",16,32),("chlorine",17,35),("argon",18,40),
        ("potassium",19,39),("calcium",20,40),("iron",26,56),("copper",29,63),("zinc",30,65),("bromine",35,80),
    ]:
        n+=1
        opts,key=_mcq([z, a, a-z, z+2], z)
        out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
            chapter="chem-02-structure-of-atom", topic="atomic-structure", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"The atomic number of {name} is {z} and its mass number is {a}. The number of protons is:",
            options=opts, answer=key,
            steps=[f"Number of protons = atomic number.", f"Protons = {z}."],
            explanation=f"Protons = Z = {z}.", tags=["atomic-structure","protons"], template_id=tid))
    return out


def tpl_bio_codons() -> list[dict]:
    out=[]; tid="tpl_bio_codons"; n=0
    for length in range(30, 6001, 3):
        codons=length//3; n+=1
        opts,key=_mcq([codons, codons+1, max(codons-1,0), length], codons)
        out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="BOTANY",
            chapter="bio-24-molecular-basis-of-inheritance", topic="genetic-code", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"A coding sequence of a gene is {length} nucleotides long. How many codons does it contain?",
            options=opts, answer=key,
            steps=[f"Each codon has 3 nucleotides.", f"Codons = {length}/3 = {codons}."],
            explanation=f"Codons = {length}/3 = {codons}.", tags=["genetic-code","codons"], template_id=tid))
    return out

def tpl_bio_gametes() -> list[dict]:
    out=[]; tid="tpl_bio_gamete_yield"; n=0
    for cells in range(1, 401):
        gametes=4*cells; n+=1
        opts,key=_mcq([gametes, 2*cells, cells, gametes+4], gametes)
        out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="ZOOLOGY",
            chapter="bio-21-human-reproduction", topic="gametogenesis", qtype="MCQ_SINGLE", difficulty=1,
            # Spermatocytes only: "4 per primary germ cell" is false for
            # oogenesis, where one primary oocyte gives one ovum
            # (r89 question-bank panel).
            stem=f"How many sperm are produced from {cells} primary spermatocytes after meiosis?",
            options=opts, answer=key,
            steps=[f"One primary spermatocyte gives 4 sperm after meiosis.", f"Sperm = 4*{cells} = {gametes}."],
            explanation=f"4*{cells} = {gametes} sperm.", tags=["meiosis","spermatogenesis"], template_id=tid))
    return out

def tpl_bio_base_count() -> list[dict]:
    out=[]; tid="tpl_bio_base_at_count"; n=0
    for total in range(100, 2001, 100):
        for pct in (10,20,25,30,40,50):
            at=total*pct//100; n+=1
            opts,key=_mcq([at, total-at, at+10, max(at-10,0)], at)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="BOTANY",
                chapter="bio-24-molecular-basis-of-inheritance", topic="dna-composition", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A DNA molecule has {total} bases, of which {pct}% are adenine. How many adenine bases are there?",
                options=opts, answer=key,
                steps=[f"Adenine count = {pct}% of {total}.", f"= {at}."],
                explanation=f"{pct}% of {total} = {at}.", tags=["dna","base-composition"], template_id=tid))
    return out

def tpl_chem_gas_volume_stp() -> list[dict]:
    out=[]; tid="tpl_chem_gas_volume_stp"; n=0
    for moles in range(1, 101):
        vol_ml=moles*22400; n+=1
        opts,key=_mcq([vol_ml, vol_ml+22400, max(vol_ml-22400,0), moles*2240], vol_ml)
        out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
            chapter="chem-01-some-basic-concepts-of-chemistry", topic="mole-concept", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"What volume (in mL) do {moles} mol of an ideal gas occupy at STP (22.4 L/mol)?",
            options=opts, answer=key,
            steps=[f"Volume = {moles} * 22.4 L = {moles*22} L approx; in mL: {moles}*22400.", f"Volume = {vol_ml} mL."],
            explanation=f"{moles}*22400 = {vol_ml} mL.", tags=["mole-concept","stp"], template_id=tid))
    return out

def tpl_chem_mass_moles_x() -> list[dict]:
    out=[]; tid="tpl_chem_mass_moles_x"; n=0
    compounds=[("methane (CH4)",16),("ammonia (NH3)",17),("oxygen (O2)",32),("nitrogen (N2)",28),
               ("carbon monoxide (CO)",28),("sulfur dioxide (SO2)",64),("hydrogen chloride (HCl)",36),
               ("calcium carbonate (CaCO3)",100),("sodium hydroxide (NaOH)",40),("sucrose (C12H22O11)",342)]
    for name,mm in compounds:
        for moles in range(1,121):
            mass=moles*mm; n+=1
            opts,key=_mcq([mass, mass+mm, max(mass-mm,0), mass+1], mass)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
                chapter="chem-01-some-basic-concepts-of-chemistry", topic="mole-concept", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The mass of {moles} mol of {name} (molar mass {mm} g/mol) is:",
                options=opts, answer=key,
                steps=[f"mass = moles * molar mass = {moles}*{mm}.", f"mass = {mass} g."],
                explanation=f"mass = {moles}*{mm} = {mass} g.", tags=["mole-concept","mass"], template_id=tid))
    return out

def tpl_chem_dilution() -> list[dict]:
    out=[]; tid="tpl_chem_dilution2"; n=0
    for m1 in (1,2,3,4,5,6,10,12):
        for v1 in (10,20,25,50,100):
            for m2 in (1,2,3,4,5):
                if (m1*v1)%m2!=0: continue
                v2=(m1*v1)//m2; n+=1
                opts,key=_mcq([v2, v2+10, max(v2-10,0), v1], v2)
                out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
                    chapter="chem-10-solutions", topic="dilution", qtype="MCQ_SINGLE", difficulty=1,
                    stem=f"{v1} mL of {m1} M solution is diluted to {m2} M. The final volume is:",
                    options=opts, answer=key,
                    steps=[f"M1*V1 = M2*V2, so V2 = {m1}*{v1}/{m2}.", f"V2 = {v2} mL."],
                    explanation=f"V2 = {m1}*{v1}/{m2} = {v2} mL.", tags=["dilution","molarity"], template_id=tid))
    return out


def tpl_chem_ph_strong_base() -> list[dict]:
    out=[]; tid="tpl_chem_ph_strong_base"; n=0
    for exp in range(1, 8):
        conc = 10 ** (-exp)
        # Same autoionization correction as the acid template at 1e-7 M.
        h = (conc + math.sqrt(conc * conc + 4e-14)) / 2
        poh = round(-math.log10(h), 1) if exp >= 7 else exp
        ph = 14 - poh
        n += 1
        opts, key = _mcq([ph, poh, ph + 1, ph - 1], ph)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
            chapter="chem-06-equilibrium", topic="ph", qtype="MCQ_SINGLE", difficulty=2,
            stem=f"The pH of a {conc:g} M NaOH solution at 298 K is:",
            options=opts, answer=key,
            steps=[f"NaOH is a strong base, so [OH-] = {conc:g} M from the base"
                   + (" plus water autoionization, giving [OH-] = "
                      f"{h:.2e} M." if exp >= 7 else "."),
                   f"pOH = -log10([OH-]) = {poh}, so pH = 14 - {poh} = {ph}."],
            explanation=f"pOH = {poh}; pH = 14 - pOH = {ph}.",
            tags=["ph","equilibrium"], template_id=tid,
        ))
    return out


def tpl_chem_stp_moles() -> list[dict]:
    out=[]; tid="tpl_chem_stp_moles"; n=0
    for litres in range(1, 101):
        moles = litres * 1000 // 22400 if False else None
        # Use exact multiples of 22.4 L so the answer is an integer.
        vol = litres * 22.4
        n += 1
        ans = litres
        opts, key = _mcq([ans, ans + 1, max(ans - 1, 0), ans * 2], ans)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
            chapter="chem-01-some-basic-concepts-of-chemistry", topic="mole-concept", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"Number of moles in {vol:g} L of an ideal gas at STP (22.4 L/mol):",
            options=opts, answer=key,
            steps=[f"n = V/22.4 = {vol:g}/22.4.", f"n = {ans} mol."],
            explanation=f"n = {vol:g}/22.4 = {ans} mol.",
            tags=["mole-concept","stp"], template_id=tid,
        ))
    return out


def tpl_phy_series_resistance() -> list[dict]:
    out=[]; tid="tpl_phy_series_resistance"; n=0
    for r1 in range(1, 31):
        for r2 in range(1, 31):
            n += 1
            ans = r1 + r2
            opts, key = _mcq([ans, r1 * r2, abs(r1 - r2), ans + 1], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-17-current-electricity", topic="series-resistance", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"Two resistors of {r1} ohm and {r2} ohm are connected in series. The equivalent resistance is:",
                options=opts, answer=key,
                steps=[f"Series: R = R1 + R2 = {r1} + {r2}.", f"R = {ans} ohm."],
                explanation=f"R = {r1} + {r2} = {ans} ohm.", tags=["resistance","series"], template_id=tid,
            ))
    return out


def tpl_bio_blood_group_phenotypes() -> list[dict]:
    out=[]; tid="tpl_bio_blood_group"; n=0
    # ABO: allele pairs -> phenotype (i is O).
    alleles=["IA","IB","i"]
    seen=set()
    for a in alleles:
        for b in alleles:
            pair=tuple(sorted([a,b]))
            if pair in seen: continue
            seen.add(pair)
            if "IA" in pair and "IB" in pair: pheno="AB"
            elif "IA" in pair: pheno="A"
            elif "IB" in pair: pheno="B"
            else: pheno="O"
            n += 1
            label=" x ".join(pair)
            opts, key = _mcq([pheno, "A", "B", "O"], pheno) if len({"A","B","O"} - {pheno})>=3 else (None, None)
            # Build 4 distinct options including the phenotype deterministically.
            order=[pheno]+[x for x in ["A","B","AB","O"] if x != pheno][:3]
            opts, key = _mcq(order, pheno)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="ZOOLOGY",
                chapter="bio-23-principles-of-inheritance-and-variation", topic="blood-groups", qtype="MCQ_SINGLE", difficulty=2,
                stem=f"A person has the ABO genotype {label}. Their blood group is:",
                options=opts, answer=key,
                steps=["IA and IB are codominant; both mask i.", f"Genotype {label} gives blood group {pheno}."],
                explanation=f"{label} -> blood group {pheno}.",
                tags=["blood-groups","inheritance"], template_id=tid,
            ))
    return out


def tpl_bio_cell_division() -> list[dict]:
    out=[]; tid="tpl_bio_cell_division"; n=0
    # One diploid cell -> how many cells after k mitotic divisions.
    for k in range(1, 13):
        ans = 2 ** k
        n += 1
        opts, key = _mcq([ans, ans // 2, ans + 2, k * 2], ans)
        out.append(_q(
            qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="BOTANY",
            chapter="bio-08-cell-the-unit-of-life", topic="cell-division", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"Starting from one cell, how many cells result after {k} mitotic divisions?",
            options=opts, answer=key,
            steps=["Each mitosis doubles the cell number.", f"After {k} divisions: 2^{k} = {ans}."],
            explanation=f"2^{k} = {ans} cells.", tags=["mitosis","cell-division"], template_id=tid,
        ))
    return out


def tpl_chem_moles_mass_x() -> list[dict]:
    out=[]; tid="tpl_chem_moles_mass_x"; n=0
    compounds=[("methane (CH4)",16),("ammonia (NH3)",17),("oxygen (O2)",32),("nitrogen (N2)",28),
               ("carbon monoxide (CO)",28),("sulfur dioxide (SO2)",64),("hydrogen chloride (HCl)",36),
               ("calcium carbonate (CaCO3)",100),("sodium hydroxide (NaOH)",40),("sucrose (C12H22O11)",342)]
    for name,mm in compounds:
        for moles in range(1,121):
            mass=moles*mm; n+=1
            opts,key=_mcq([moles, moles+1, max(moles-1,0), mass], moles)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
                chapter="chem-01-some-basic-concepts-of-chemistry", topic="mole-concept", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The number of moles in {mass} g of {name} (molar mass {mm} g/mol) is:",
                options=opts, answer=key,
                steps=[f"moles = mass / molar mass = {mass}/{mm}.", f"moles = {moles}."],
                explanation=f"n = {mass}/{mm} = {moles} mol.", tags=["mole-concept","moles"], template_id=tid))
    return out


def tpl_chem_atoms_in_molecule() -> list[dict]:
    out=[]; tid="tpl_chem_atoms_in_molecule"; n=0
    molecules=[("H2O",3),("CO2",3),("CH4",5),("NH3",4),("O2",2),("N2",2),("H2SO4",7),("C6H12O6",24),
               ("CaCO3",5),("NaOH",3),("HCl",2),("C2H6",8)]
    for formula,atoms in molecules:
        for count in range(1,201):
            total=atoms*count; n+=1
            opts,key=_mcq([total, atoms+count, max(total-1,0), count], total)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="CHEMISTRY",
                chapter="chem-01-some-basic-concepts-of-chemistry", topic="mole-concept", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"The total number of atoms in {count} molecule(s) of {formula} is:",
                options=opts, answer=key,
                steps=[f"{formula} has {atoms} atoms per molecule.", f"Total = {atoms}*{count} = {total}."],
                explanation=f"{atoms}*{count} = {total} atoms.", tags=["mole-concept","atoms"], template_id=tid))
    return out


def tpl_bio_chromatids() -> list[dict]:
    out=[]; tid="tpl_bio_chromatids_metaphase"; n=0
    for dip in range(2, 102, 2):
        chromatids = 2 * dip
        n+=1
        opts,key=_mcq([chromatids, dip, dip//2, chromatids+2], chromatids)
        out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="BOTANY",
            chapter="bio-08-cell-the-unit-of-life", topic="cell-division", qtype="MCQ_SINGLE", difficulty=2,
            stem=f"A somatic cell has 2n = {dip}. At metaphase of mitosis, the number of chromatids is:",
            options=opts, answer=key,
            steps=["At metaphase each chromosome has two sister chromatids.", f"Chromosomes = {dip}, chromatids = 2*{dip} = {chromatids}."],
            explanation=f"2 x {dip} = {chromatids} chromatids.", tags=["mitosis","chromatids"], template_id=tid))
    return out


def tph_bio_autosomes() -> list[dict]:
    out=[]; tid="tpl_bio_autosomes"; n=0
    for dip in range(2, 102, 2):
        autosomes = dip - 2
        n+=1
        opts,key=_mcq([autosomes, dip, dip//2, autosomes+2], autosomes)
        out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="ZOOLOGY",
            chapter="bio-24-molecular-basis-of-inheritance", topic="chromosomes", qtype="MCQ_SINGLE", difficulty=1,
            stem=f"In a diploid animal cell with 2n = {dip} and two sex chromosomes, the number of autosomes is:",
            options=opts, answer=key,
            steps=["Autosomes = total chromosomes - sex chromosomes (2).", f"= {dip} - 2 = {autosomes}."],
            explanation=f"{dip} - 2 = {autosomes} autosomes.", tags=["chromosomes","autosomes"], template_id=tid))
    return out


def tpl_phy_parallel_resistance() -> list[dict]:
    out=[]; tid="tpl_phy_parallel_resistance"; n=0
    for r1 in range(1, 41):
        for r2 in range(1, 41):
            prod=r1*r2; tot=r1+r2
            if prod % tot: continue
            req=prod//tot; n+=1
            opts,key=_mcq([req, tot, prod, max(req-1,0)], req)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-17-current-electricity", topic="parallel-resistance", qtype="MCQ_SINGLE", difficulty=2,
                stem=f"Two resistors of {r1} ohm and {r2} ohm are in parallel. The equivalent resistance is:",
                options=opts, answer=key,
                steps=[f"1/R = 1/{r1} + 1/{r2} = ({r1}+{r2})/({r1}*{r2}).", f"R = {prod}/{tot} = {req} ohm."],
                explanation=f"R = {r1}*{r2}/({r1}+{r2}) = {req} ohm.", tags=["resistance","parallel"], template_id=tid))
    return out


def tpl_phy_pressure() -> list[dict]:
    out=[]; tid="tpl_phy_pressure"; n=0
    for F in range(1, 41):
        for A in range(1, 41):
            p=F//A if A else 0
            if A==0 or F % A: continue
            n+=1
            opts,key=_mcq([p, p+1, max(p-1,0), F+A], p)
            out.append(_q(qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-09-mechanical-properties-of-fluids", topic="pressure", qtype="MCQ_SINGLE", difficulty=1,
                stem=f"A force of {F} N acts on an area of {A} m^2. The pressure is:",
                options=opts, answer=key,
                steps=[f"P = F/A = {F}/{A}.", f"P = {p} Pa."],
                explanation=f"P = {F}/{A} = {p} Pa.", tags=["pressure","fluids"], template_id=tid))
    return out


_AR_OPTIONS = [
    "Both A and R are true and R is the correct explanation of A.",
    "Both A and R are true but R is not the correct explanation of A.",
    "A is true but R is false.",
    "A is false but R is true.",
]


def _ar(qid, subject, chapter, topic, assertion, reason, key, steps, tags):
    """One assertion-reason item using the standard four-option template."""
    return _q(
        qid=qid, exam="NEET", exam_mask=4, subject=subject, chapter=chapter,
        topic=topic, qtype="ASSERTION_REASON", difficulty=2,
        stem=f"Assertion (A): {assertion}\nReason (R): {reason}",
        options=list(_AR_OPTIONS), answer="ABCD"[key],
        steps=steps, explanation=steps[-1], tags=tags,
        template_id="tpl_ar_ohms_law",
    )


def tpl_assertion_reason() -> list[dict]:
    out = []
    facts = [
        (
            "If the voltage across a fixed resistor doubles, the current through it doubles.",
            "For an ohmic conductor at constant temperature the current is directly proportional to the voltage.",
            0,
            [
                "Ohm's law: I = V/R with R constant.",
                "Doubling V doubles I - and the reason is exactly that proportionality.",
            ],
            "PHYSICS", "phy-17-current-electricity", "ohms-law",
        ),
        (
            "If the voltage across a fixed resistor doubles, the power dissipated in it doubles.",
            "The resistor obeys Ohm's law.",
            3,
            [
                "Power is P = V*I = V^2/R: doubling V quadruples P, so A is false.",
                "The resistor does obey Ohm's law, so R is true but does not make A true.",
            ],
            "PHYSICS", "phy-17-current-electricity", "electric-power",
        ),
        (
            "If the voltage across a fixed resistor doubles, the power dissipated in it quadruples.",
            "Power is P = V/I.",
            2,
            [
                "P = V^2/R, so doubling V quadruples P: A is true.",
                "P = V/I is wrong (P = V*I), so R is false.",
            ],
            "PHYSICS", "phy-17-current-electricity", "electric-power",
        ),
        (
            "The current through every resistor in a series circuit is the same.",
            "The voltage across every resistor in a parallel circuit is the same.",
            1,
            [
                "Both statements are true: series has one path, parallel shares the same nodes.",
                "But the second fact does not explain the first - different circuit.",
            ],
            "PHYSICS", "phy-17-current-electricity", "circuits",
        ),
        (
            "The kinetic energy of a moving body is always positive.",
            "Kinetic energy is proportional to the square of the speed.",
            0,
            [
                "KE = (1/2) m v^2 is non-negative for any real v, and zero only at rest.",
                "The squared-speed dependence is why the sign cannot be negative.",
            ],
            "PHYSICS", "phy-05-work-energy-and-power", "kinetic-energy",
        ),
        (
            "A body thrown upward has zero acceleration at its highest point.",
            "At the highest point its velocity is momentarily zero.",
            3,
            [
                "The velocity is zero there, but gravity still accelerates it (about 9.8 m/s^2 downward), so A is false.",
                "The reason is true.",
            ],
            "PHYSICS", "phy-02-motion-in-a-straight-line", "projectile",
        ),
        (
            "Two resistors of equal value in parallel have half the resistance of one of them.",
            "For parallel resistors 1/R = 1/R1 + 1/R2.",
            0,
            [
                "With R1 = R2 = R: 1/Rp = 2/R, so Rp = R/2.",
                "The formula is exactly the explanation.",
            ],
            "PHYSICS", "phy-17-current-electricity", "parallel-resistance",
        ),
        (
            "Water boils at a lower temperature at high altitude.",
            "The boiling point rises as external pressure rises.",
            0,
            [
                "At altitude the atmospheric pressure is lower.",
                "A lower external pressure means boiling (vapour pressure = external pressure) happens at a lower temperature.",
            ],
            "CHEMISTRY", "chem-10-solutions", "boiling-point",
        ),
        (
            "A solution of sodium chloride in water conducts electricity.",
            "Sodium chloride is a covalent compound.",
            2,
            [
                "Dissolved NaCl gives mobile Na+ and Cl- ions, so it conducts: A is true.",
                "NaCl is ionic, not covalent - R is false.",
            ],
            "CHEMISTRY", "chem-04-chemical-bonding-and-molecular-structure", "ionic-bonding",
        ),
        (
            "The pH of 0.1 M HCl is 1.",
            "HCl is a strong acid that dissociates completely in water.",
            0,
            [
                "[H+] = 0.1 M for complete dissociation, so pH = -log10(0.1) = 1.",
                "Complete dissociation is exactly why [H+] equals the acid concentration.",
            ],
            "CHEMISTRY", "chem-06-equilibrium", "ph",
        ),
        (
            "The oxidation number of oxygen is always -2.",
            "Oxygen is more electronegative than most elements.",
            3,
            [
                "In OF2 oxygen is +2 and in H2O2 it is -1, so A is false.",
                "The electronegativity statement is true but does not make A true.",
            ],
            "CHEMISTRY", "chem-07-redox-reactions", "oxidation-number",
        ),
        (
            "A catalyst increases the equilibrium constant of a reaction.",
            "A catalyst lowers the activation energy.",
            3,
            [
                "A catalyst speeds both directions equally and leaves K unchanged, so A is false.",
                "It does lower the activation energy, so R is true.",
            ],
            "CHEMISTRY", "chem-12-chemical-kinetics", "catalyst",
        ),
        (
            "Mitochondria are called the powerhouse of the cell.",
            "They oxidise food molecules and synthesise most of the cell's ATP.",
            0,
            [
                "ATP from oxidative phosphorylation is the energy currency the cell runs on.",
                "That is exactly what earns the nickname.",
            ],
            "ZOOLOGY", "bio-08-cell-the-unit-of-life", "mitochondria",
        ),
        (
            "Enzymes are consumed during the reactions they catalyse.",
            "Enzymes lower the activation energy of a reaction.",
            3,
            [
                "Enzymes are catalysts: they are regenerated, not consumed, so A is false.",
                "Lowering activation energy is exactly what they do - R is true.",
            ],
            "BOTANY", "bio-09-biomolecules", "enzymes",
        ),
        (
            "Photosynthesis produces oxygen in plants.",
            "Respiration consumes oxygen in plants.",
            1,
            [
                "Both are true: photosynthesis releases O2, respiration uses it.",
                "Respiration does not explain why photosynthesis produces O2.",
            ],
            "BOTANY", "bio-11-photosynthesis-in-higher-plants", "photosynthesis",
        ),
        (
            "In a first-order reaction the half-life depends on the initial concentration.",
            "For a first-order reaction rate = k[A].",
            3,
            [
                "t(1/2) = ln2/k is independent of [A]0, so A is false.",
                "Rate = k[A] is true.",
            ],
            "CHEMISTRY", "chem-12-chemical-kinetics", "first-order",
        ),
    ]
    for i, (a, r, key, steps, subj, chap, topic) in enumerate(facts, start=1):
        out.append(_ar(f"tpl_ar_ohms_law-{i}", subj, chap, topic, a, r, key,
                       steps, ["assertion-reason"]))
    return out


def tpl_mcq_multi_divisibility() -> list[dict]:
    out = []
    tid = "tpl_math_multi_divisibility"
    n = 0
    statements = [
        "N is even.",
        "N is divisible by 3.",
        "N is a perfect square.",
        "N is greater than 500.",
    ]
    for N in range(10, 1001):
        truth = [
            N % 2 == 0,
            N % 3 == 0,
            int(N**0.5) ** 2 == N,
            N > 500,
        ]
        true_keys = ["ABCD"[i] for i, t in enumerate(truth) if t]
        # Keep only items with a meaningful multi-answer (2 or 3 true).
        if len(true_keys) not in (2, 3):
            continue
        n += 1
        out.append(_q(
            # Multi-correct is a JEE Advanced format: neither NEET nor
            # JEE Main asks it (r89 question-bank panel).
            qid=f"{tid}-{n}", exam="JEE_ADV", exam_mask=2, subject="MATHEMATICS",
            chapter="math-01-sets", topic="number-properties",
            qtype="MCQ_MULTI", difficulty=2,
            stem=f"For N = {N}, select ALL the statements that are true:",
            options=list(statements), answer=true_keys,
            steps=[
                f"N = {N}.",
                "Check each: even?" + (" yes" if truth[0] else " no")
                + "; divisible by 3?" + (" yes" if truth[1] else " no")
                + "; perfect square?" + (" yes" if truth[2] else " no")
                + "; > 500?" + (" yes" if truth[3] else " no") + ".",
                f"Correct statements: {', '.join(true_keys)}.",
            ],
            explanation=f"Only {', '.join(true_keys)} hold for N = {N}.",
            tags=["multi-correct", "number-properties"], template_id=tid,
        ))
    return out


def tpl_num_decimal_speed() -> list[dict]:
    out = []
    tid = "tpl_phy_num_decimal_speed"
    n = 0
    for d in range(10, 501, 10):
        for t in (2, 4, 5, 8):
            ans = d / t
            if round(ans, 2) != ans:
                continue
            n += 1
            out.append(_q(
                qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="PHYSICS",
                chapter="phy-02-motion-in-a-straight-line", topic="speed",
                qtype="NUM_DECIMAL", difficulty=2,
                stem=f"A body covers {d} m in {t} s at constant speed. Its speed in m/s is:",
                options=None, answer=ans,
                steps=[f"speed = distance/time = {d}/{t}.", f"= {ans} m/s."],
                explanation=f"{d}/{t} = {ans} m/s.",
                tags=["speed", "decimal"], template_id=tid,
            ))
    return out


def tpl_matrix_fraction_decimal() -> list[dict]:
    out = []
    tid = "tpl_math_fraction_decimal"
    n = 0
    table = {
        "1/2": "0.5", "1/4": "0.25", "3/4": "0.75", "1/5": "0.2",
        "2/5": "0.4", "3/5": "0.6", "1/8": "0.125", "3/8": "0.375",
    }
    fracs = list(table)
    for start in range(0, len(fracs) - 2):
        rows = fracs[start:start + 3]
        wanted = [table[r] for r in rows]
        # Columns: the three correct decimals plus one distractor.
        distractors = [v for v in table.values() if v not in wanted]
        cols = wanted + [distractors[start % len(distractors)]]
        mapping = {}
        options = []
        for ri, frac in enumerate(rows):
            row_key = f"R{ri+1}"
            options.append({"key": row_key, "text": frac})
            mapping[row_key] = []
        for ci, dec in enumerate(cols):
            col_key = f"C{ci+1}"
            options.append({"key": col_key, "text": dec})
            for ri, frac in enumerate(rows):
                if table[frac] == dec:
                    mapping[f"R{ri+1}"].append(col_key)
        n += 1
        out.append(_q(
            qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1, subject="MATHEMATICS",
            chapter="math-01-sets", topic="fractions-decimals",
            qtype="MATRIX_MATCH", difficulty=2,
            stem="Match each fraction to its decimal value.",
            options=options,
            answer={"mapping": mapping},
            steps=[
                "Divide numerator by denominator for each fraction.",
                "; ".join(f"{r} = {table[r]}" for r in rows) + ".",
            ],
            explanation="; ".join(f"{r} = {table[r]}" for r in rows) + ".",
            tags=["matrix-match", "fractions"], template_id=tid,
        ))
    return out

def tpl_math_lp_max() -> list[dict]:
    """Linear programming: max of x + y under x<=a, y<=b, x+y<=c.

    The maximum of x + y is exactly min(a + b, c) (the feasible region is a
    rectangle cut by a diagonal), so the key is computed, never guessed.
    """
    out = []
    tid = "tpl_math_lp_max"
    n = 0
    for a in range(2, 11):
        for b in range(2, 11):
            for c in range(2, a + b + 1):
                n += 1
                ans = min(a + b, c)
                candidates = [ans, a + b, c, a, b]
                seen = []
                for v in candidates:
                    if v not in seen:
                        seen.append(v)
                while len(seen) < 4:
                    seen.append(seen[-1] + 1)
                opts, key = _mcq(seen[:4], ans)
                out.append(_q(
                    qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1,
                    subject="MATHEMATICS",
                    chapter="math-26-linear-programming",
                    topic="linear-programming", qtype="MCQ_SINGLE",
                    difficulty=2,
                    stem=(
                        f"The maximum value of z = x + y subject to x <= {a}, "
                        f"y <= {b}, x + y <= {c}, x >= 0, y >= 0 is:"
                    ),
                    options=opts, answer=key,
                    steps=[
                        "The vertices are (0,0), the axis intercepts and the "
                        "corner where the constraints meet.",
                        f"z = x + y is largest where the feasible region is "
                        f"widest: min(a + b, c) = min({a + b}, {c}) = {ans}.",
                    ],
                    explanation=(
                        f"The best vertex gives z = min({a + b}, {c}) = {ans}."
                    ),
                    tags=["linear-programming"], template_id=tid,
                ))
    return out


def tpl_math_composite() -> list[dict]:
    """Composition of two linear functions at a point."""
    out = []
    tid = "tpl_math_composite"
    n = 0
    for a in range(2, 6):
        for b in range(-3, 4):
            for c in range(2, 6):
                for d in range(-3, 4):
                    for k in (-2, 1, 3):
                        n += 1
                        inner = c * k + d
                        ans = a * inner + b
                        opts, key = _mcq(
                            [ans, a * k + b, inner, c * ans + d], ans
                        )
                        out.append(_q(
                            qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1,
                            subject="MATHEMATICS",
                            chapter="math-15-relations-and-functions",
                            topic="composition", qtype="MCQ_SINGLE",
                            difficulty=1,
                            stem=(
                                f"If f(x) = {a}x + ({b}) and g(x) = {c}x + "
                                f"({d}), then f(g({k})) is:"
                            ),
                            options=opts, answer=key,
                            steps=[
                                f"g({k}) = {c}*{k} + ({d}) = {inner}.",
                                f"f({inner}) = {a}*{inner} + ({b}) = {ans}.",
                            ],
                            explanation=f"f(g({k})) = {ans}.",
                            tags=["functions", "composition"], template_id=tid,
                        ))
    return out


def tpl_math_area_line() -> list[dict]:
    """Area under y = m x from 0 to b (integral m b^2 / 2)."""
    out = []
    tid = "tpl_math_area_line"
    n = 0
    for m in range(1, 13):
        for b in range(1, 13):
            area2 = m * b * b
            if area2 % 2:
                continue
            ans = area2 // 2
            n += 1
            opts, key = _mcq([ans, m * b, area2, b * b], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1,
                subject="MATHEMATICS",
                chapter="math-22-application-of-the-integrals",
                topic="area-under-curve", qtype="MCQ_SINGLE", difficulty=2,
                stem=(
                    f"The area bounded by y = {m}x, the x-axis and x = {b} is:"
                ),
                options=opts, answer=key,
                steps=[
                    f"Area = integral from 0 to {b} of {m}x dx = "
                    f"{m}*x^2/2 evaluated at {b}.",
                    f"= {m}*{b}^2/2 = {ans}.",
                ],
                explanation=f"Area = {m}*{b}^2/2 = {ans}.",
                tags=["area", "integrals"], template_id=tid,
            ))
    return out


def tpl_phy_young_modulus() -> list[dict]:
    """Young's modulus Y = F L / (A dL), all lengths in mm so Y is N/mm^2."""
    out = []
    tid = "tpl_phy_young_modulus"
    n = 0
    for F in (10, 20, 50, 100):
        for L in (100, 200, 500, 1000):
            for A in (1, 2, 4, 5):
                for dL in (1, 2, 5):
                    den = A * dL
                    if (F * L) % den:
                        continue
                    Y = F * L // den
                    n += 1
                    opts, key = _mcq([Y, Y * 10, den, F + L], Y)
                    out.append(_q(
                        qid=f"{tid}-{n}", exam="NEET", exam_mask=4,
                        subject="PHYSICS",
                        chapter="phy-08-mechanical-properties-of-solids",
                        topic="young-modulus", qtype="MCQ_SINGLE",
                        difficulty=2,
                        stem=(
                            f"A wire of length {L} mm and cross-section {A} "
                            f"mm^2 stretches by {dL} mm under a force of "
                            f"{F} N. Its Young's modulus in N/mm^2 is:"
                        ),
                        options=opts, answer=key,
                        steps=[
                            "Stress = F/A and strain = dL/L, so "
                            "Y = F*L/(A*dL) with every length in mm.",
                            f"Y = {F}*{L}/({A}*{dL}) = {Y} N/mm^2.",
                        ],
                        explanation=f"Y = {F}*{L}/({A}*{dL}) = {Y} N/mm^2.",
                        tags=["young-modulus", "elasticity"], template_id=tid,
                    ))
    return out


def tpl_phy_magnetic_moment() -> list[dict]:
    """Magnetic moment of a bar magnet: M = pole strength x length."""
    out = []
    tid = "tpl_phy_magnetic_moment"
    n = 0
    for m in range(1, 41):
        for L in range(1, 21):
            n += 1
            ans = m * L
            opts, key = _mcq([ans, m + L, ans + m, max(ans - L, 0)], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-19-magnetism-and-matter",
                topic="magnetic-moment", qtype="MCQ_SINGLE", difficulty=1,
                stem=(
                    f"A bar magnet of length {L} m has pole strength {m} A m. "
                    f"Its magnetic moment in A m^2 is:"
                ),
                options=opts, answer=key,
                steps=[
                    "M = pole strength * distance between the poles.",
                    f"M = {m} * {L} = {ans} A m^2.",
                ],
                explanation=f"M = {m}*{L} = {ans} A m^2.",
                tags=["magnetic-moment", "magnetism"], template_id=tid,
            ))
    return out

def tpl_math_function_count() -> list[dict]:
    """Number of functions from an m-element set to an n-element set: n^m."""
    out = []
    tid = "tpl_math_function_count"
    n = 0
    for m in range(1, 6):
        for size in range(1, 6):
            ans = size ** m
            n += 1
            opts, key = _mcq([ans, size * m, m ** size, ans + size], ans)
            out.append(_q(
                qid=f"{tid}-{n}", exam="JEE_MAIN", exam_mask=1,
                subject="MATHEMATICS",
                chapter="math-02-relations-and-functions",
                topic="counting-functions", qtype="MCQ_SINGLE", difficulty=2,
                stem=(
                    f"The number of functions from a set with {m} element(s) "
                    f"to a set with {size} element(s) is:"
                ),
                options=opts, answer=key,
                steps=[
                    f"Each of the {m} domain elements independently picks "
                    f"one of {size} images.",
                    f"Total = {size}^{m} = {ans}.",
                ],
                explanation=f"{size}^{m} = {ans} functions.",
                tags=["functions", "counting"], template_id=tid,
            ))
    return out


def tpl_phy_ke_ratio() -> list[dict]:
    """Mean kinetic energy of a gas molecule scales with T: KE2/KE1 = T2/T1."""
    out = []
    tid = "tpl_phy_ke_ratio"
    n = 0
    for t1 in (100, 200, 300):
        for factor in (2, 3, 4):
            t2 = t1 * factor
            n += 1
            opts, key = _mcq([factor, factor + 1, t2, t1], factor)
            out.append(_q(
                qid=f"{tid}-{n}", exam="NEET", exam_mask=4, subject="PHYSICS",
                chapter="phy-12-kinetic-theory", topic="kinetic-energy",
                qtype="MCQ_SINGLE", difficulty=1,
                stem=(
                    f"The temperature of a gas rises from {t1} K to {t2} K. "
                    f"The mean kinetic energy of its molecules becomes:"
                ),
                options=[f"{o} times the original" for o in opts],
                answer=key,
                steps=[
                    "Mean KE per molecule = (3/2) k T, proportional to T.",
                    f"KE2/KE1 = T2/T1 = {t2}/{t1} = {factor}.",
                ],
                explanation=f"KE scales with T: {t2}/{t1} = {factor}.",
                tags=["kinetic-theory", "temperature"], template_id=tid,
            ))
    return out
# Registry in stable order (sharding slices this list)
TEMPLATES = [
    tpl_math_ap_nth,
    tpl_math_ap_sum,
    tpl_math_gp_nth,
    tpl_math_quadratic_roots_sum,
    tpl_math_quadratic_roots_product,
    tpl_math_derivative_power,
    tpl_math_integral_power,
    tpl_math_ncr,
    tpl_math_determinant_2x2,
    tpl_phy_ohms_law,
    tpl_phy_power_electric,
    tpl_phy_kinetic_energy,
    tpl_phy_potential_energy,
    tpl_phy_wave_speed,
    tpl_phy_capacitor_charge,
    tpl_chem_moles,
    tpl_chem_ph_strong_acid,
    tpl_chem_molarity,
    tpl_chem_atomic_number,
    tpl_chem_electrons,
    tpl_chem_protons,
    tpl_bio_chromosome_number,
    tpl_math_sum_n,
    tpl_math_linear_eq,
    tpl_math_square,
    tpl_math_cube,
    tpl_math_percentage,
    tpl_phy_force,
    tpl_phy_momentum,
    tpl_phy_period,
    tpl_phy_work,
    tpl_phy_density,
    tpl_phy_speed,
    tpl_bio_codons,
    tpl_bio_gametes,
    tpl_bio_base_count,
    tpl_chem_gas_volume_stp,
    tpl_chem_mass_moles_x,
    tpl_chem_dilution,
    tpl_chem_ph_strong_base,
    tpl_chem_stp_moles,
    tpl_phy_series_resistance,
    tpl_bio_blood_group_phenotypes,
    tpl_bio_cell_division,
    tpl_chem_moles_mass_x,
    tpl_chem_atoms_in_molecule,
    tpl_bio_chromatids,
    tph_bio_autosomes,
    tpl_phy_parallel_resistance,
    tpl_phy_pressure,
    tpl_assertion_reason,
    tpl_mcq_multi_divisibility,
    tpl_num_decimal_speed,
    tpl_matrix_fraction_decimal,
    tpl_math_lp_max,
    tpl_math_composite,
    tpl_math_area_line,
    tpl_phy_young_modulus,
    tpl_phy_magnetic_moment,
    tpl_math_function_count,
    tpl_phy_ke_ratio,
]


def _numeric_variants(all_q: list[dict]) -> list[dict]:
    """Numeric-entry siblings of MCQ questions whose key is a plain number.

    Both exams ask integer/decimal type items, but the numeric templates only
    cover a few chapters. The answer here is the MCQ's own correct option -
    no new math - so the variant is exactly as verified as its source. Ids
    keep the `${templateId}-${n}` shape by suffixing the source template and
    reusing the source counter (append-only for the same reason).
    """
    out: list[dict] = []
    # Two per chapter per type is enough to make the type present
    # everywhere; more would bloat the bundled pack (103 MB at 56k
    # variants) without adding a distinct solving mode.
    per_chapter: dict[tuple[str, str], int] = {}
    for q in all_q:
        if q.get("type") != "MCQ_SINGLE":
            continue
        options = q.get("optionsJson") or []
        correct = (q.get("answerJson") or {}).get("correct")
        text = next(
            (o.get("text") for o in options if o.get("key") == correct), None
        )
        if not isinstance(text, str):
            continue
        try:
            value = float(text)
        except ValueError:
            continue
        if not math.isfinite(value):
            continue
        src_tid = q.get("templateId") or q["id"].rsplit("-", 1)[0]
        n = q["id"].rsplit("-", 1)[1]
        is_int = value.is_integer()
        chapter = q.get("chapterId", "")
        if per_chapter.get((chapter, "NUM_INT"), 0) >= 2:
            is_int = False
        base = dict(q)
        base.pop("canonicalHash", None)
        if is_int:
            per_chapter[(chapter, "NUM_INT")] = (
                per_chapter.get((chapter, "NUM_INT"), 0) + 1
            )
            v = dict(base)
            v.update(
                id=f"{src_tid}_numint-{n}",
                templateId=f"{src_tid}_numint",
                type="NUM_INT",
                stem=q["stemJson"]["text"]
                + " (enter the numerical value)",
                optionsJson=None,
                answerJson={"value": int(value), "tolerance": 0},
            )
            v["stemJson"] = {"text": v["stem"], "canonical": _canon(v["stem"])}
            v["solutionJson"] = {
                "steps": list(q["solutionJson"].get("steps", []))
                + [f"Enter the value numerically: {int(value)}."]
            }
            v["explanation"] = q["explanation"] + f" The value is {int(value)}."
            out.append(v)
        if per_chapter.get((chapter, "NUM_DECIMAL"), 0) >= 2:
            continue
        per_chapter[(chapter, "NUM_DECIMAL")] = (
            per_chapter.get((chapter, "NUM_DECIMAL"), 0) + 1
        )
        v = dict(base)
        v.update(
            id=f"{src_tid}_numdec-{n}",
            templateId=f"{src_tid}_numdec",
            type="NUM_DECIMAL",
            stem=q["stemJson"]["text"] + " (enter the value as a decimal)",
            optionsJson=None,
            answerJson={"value": value, "tolerance": 0.01},
        )
        v["stemJson"] = {"text": v["stem"], "canonical": _canon(v["stem"])}
        v["solutionJson"] = {
            "steps": list(q["solutionJson"].get("steps", []))
            + [f"Enter the value as a decimal: {_fmt(value)}."]
        }
        v["explanation"] = q["explanation"] + f" The value is {_fmt(value)}."
        out.append(v)
    return out


def _statement_grid_variants(all_q: list[dict]) -> list[dict]:
    """Per-statement true/false siblings of multi-correct questions.

    A multi-correct item already carries four statements whose truth values
    were verified when the correct key set was authored; a statement grid
    asks for exactly those truth values one by one, so it needs no new
    chemistry/maths to verify. Capped like the numeric variants.
    """
    out: list[dict] = []
    per_chapter: dict[str, int] = {}
    for q in all_q:
        if q.get("type") != "MCQ_MULTI":
            continue
        options = q.get("optionsJson") or []
        correct = (q.get("answerJson") or {}).get("correct")
        if not isinstance(correct, list) or not options:
            continue
        chapter = q.get("chapterId", "")
        if per_chapter.get(chapter, 0) >= 4:
            continue
        per_chapter[chapter] = per_chapter.get(chapter, 0) + 1
        src_tid = q.get("templateId") or q["id"].rsplit("-", 1)[0]
        n = q["id"].rsplit("-", 1)[1]
        v = dict(q)
        v.pop("canonicalHash", None)
        marks = {
            o["key"]: o["key"] in correct
            for o in options
            if isinstance(o, dict) and "key" in o
        }
        stem = q["stemJson"]["text"] + " Mark each statement true or false."
        v.update(
            id=f"{src_tid}_sgrid-{n}",
            templateId=f"{src_tid}_sgrid",
            type="STATEMENT_GRID",
            stemJson={"text": stem, "canonical": _canon(stem)},
            answerJson={"marks": marks},
        )
        v["solutionJson"] = {
            "steps": list(q["solutionJson"].get("steps", []))
            + [
                "Mark each statement with its truth value: "
                + "; ".join(
                    f"{k} is {'true' if t else 'false'}"
                    for k, t in marks.items()
                )
                + "."
            ]
        }
        out.append(v)
    return out


def generate_all() -> list[dict]:
    out: list[dict] = []
    for fn in TEMPLATES:
        out.extend(fn())
    out.extend(_numeric_variants(list(out)))
    out.extend(_statement_grid_variants(list(out)))
    # stable de-dupe by id
    seen: set[str] = set()
    uniq: list[dict] = []
    for q in out:
        if q["id"] in seen:
            raise SystemExit(f"duplicate generated id: {q['id']}")
        seen.add(q["id"])
        uniq.append(q)
    return uniq


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--worker", type=int, default=0)
    ap.add_argument("--workers", type=int, default=1)
    ap.add_argument("--out", default="-")
    ap.add_argument("--all", action="store_true")
    args = ap.parse_args()

    all_q = generate_all()
    if args.all or args.workers <= 1:
        shard = all_q
    else:
        shard = [q for i, q in enumerate(all_q) if i % args.workers == args.worker]
    payload = {"pack_id": "generated_v2_shard", "version": 1, "source": "generated", "questions": shard}
    text = json.dumps(payload, ensure_ascii=False, indent=2) + "\n"
    if args.out == "-":
        print(text)
    else:
        with open(args.out, "w", encoding="utf-8") as f:
            f.write(text)
        print(f"wrote {len(shard)} questions to {args.out}")


if __name__ == "__main__":
    main()
