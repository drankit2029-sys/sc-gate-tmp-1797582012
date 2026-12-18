# Feature-set design pipeline — autonomous multi-agent, auto-correcting

Co-designed with the owner 2026-12-09. Owner decisions recorded here:
**deeper/stricter** · **fully autonomous** (owner reviews only the final
deliverable and may send it back) · **constraints challengeable with evidence**
(offline/no-ads/no-accounts are hypotheses; agents must bring evidence
for/against, owner decides at final review).

Orchestrator (this session) defines briefs/rubric/gates, assigns subagents,
spot-checks, synthesizes, owns corrections and the final deliverable.
No agent grades its own output.

**Subagent model policy (owner, 2026-12-10): all subagent spawns use
`opencode/subq-savant-1.4-free`.** (Agents already mid-run at the time of
the instruction finish their current task; every subsequent spawn,
follow-up round, critic and revision uses SubQ Savant Free.)

## Objective

Design the optimal v1 feature set for Study Companion v2 (Flutter, all
devices, NEET/JEE aspirants, India-first) from *web-sourced, reality-based*
evidence — competitor reality, current exam reality, real student pain
points, pricing/monetization reality, and real platform feasibility —
then let an adversarial critic + independent validation pass auto-correct
the proposal until it passes the rubric below.

Baseline hypothesis under test (from v1 spec, `PLAN.md`): Mistake Vault +
FSRS review + solve-to-unlock blocker + Digital OMR + syllabus checklist +
formula decks + widget/reminders + backup; offline-first; no accounts,
no servers, no ads, no billing, no analytics. Every element may be
validated, re-scoped, or killed with evidence.

## Stages

### Stage 0 — Orchestrator brief (this file)

### Stage 1 — Parallel reality scans (5 subagents)
Live web sources required; every load-bearing claim cited (URL, accessed
Dec 2026); no fabricated metrics — "not found" is a valid finding.
Resilience rule (learned in the paused run): if `websearch` fails
(HTTP 402/429 observed), fall back to direct `webfetch`/curl of known
official URLs (pub.dev, NTA/NCERT sites, Play Store pages, vendor sites),
then to **VM-proxied fetch** (`ssh kinetix3d 'curl ... <url>'` — added by
owner direction 2026-12-10). Orchestrator-verified 2026-12-10: the VM tier
does **not** unlock Reddit — reddit.com returns 403 from the VM's
datacenter IP exactly as from the laptop (new/old/search.json/.rss),
DDG lite returns 202 challenges and Brave 429 from both, redlib mirrors
429/403, pullpush 403/404. Record access failures as findings with codes,
never as silent gaps; "not found" is a valid finding.
**Reddit archive route that works (verified 2026-12-10):** the Arctic
Shift API (`arctic-shift.photon-reddit.com/api/posts|comments/search`) —
the developer-standard Pushshift successor — returns real post JSON from
the laptop (bare `subreddit=` fetches 200; keyword `title=`/`body=`
searches on large subs often 422/timeout, so fetch bare windows and
filter client-side; polite sleeps, light `fields=`). Reddit's own API
needs owner-registered OAuth app approval (no credentials exist in this
fleet). **Quora:** no API exists; direct fetch is Cloudflare-403 from
both egresses — developers use headless+residential proxies or paid
scraping services, out of scope here; Bing-snippet mining is the only
free fallback and is low-signal.

1. **Competitor & market scan** — `research/01-competitor-market.md`
   Per-feature competitors (SR apps, NEET/JEE platforms, blocker/focus,
   OMR/scanner, mistake-log analogues): features, platforms, published
   scale, whitespace, graveyard signals.
2. **Exam & syllabus reality (2025–26)** — `research/02-exam-syllabus-reality.md`
   NTA NEET-UG/JEE Main patterns, NCERT rationalised chapter lists/counts,
   weightages, recent changes; verifies v1 claims (174 chapters, 180Q/75Q, +4/−1).
3. **Student pain points** — `research/03-student-pain-points.md`
   Reddit/forums/Play-review themes: revision forgetting, distraction,
   tracking burden, price resistance, low-end-device/offline realities.
4. **Platform & feasibility reality** — `research/04-platform-feasibility.md`
   Flutter truth per platform (Android/iOS/desktop/web): DB, camera,
   blocking/usage-stats (+ Play/iOS policy), notifications, widgets,
   files/background limits; FSRS-5 vs 6 current state.
5. **Pricing & monetization reality** — `research/05-pricing-monetization.md`
   ₹ price points of comparable Indian student apps (PW, Testbook, Forest,
   AnkiMobile, Quizlet…), free-with-ads vs freemium vs paid evidence,
   willingness-to-pay signals, Play/Billing policy constraints, and a
   verdict on the no-ads/no-billing hypothesis specifically.

### Stage 2 — Synthesis (orchestrator)
Gap analysis + draft feature set from Stage 1: KEEP / CUT / ADD / DEFER per
hypothesis feature, each tied to cited evidence; MVP cut sized for a
solo/small team (PLAN.md M1–M8).

### Stage 3 — Adversarial critic (independent subagent)
`research/06-critic-review.md`. Attacks the draft: re-fetches a citation
sample, hunts contradictions, platform impossibilities, scope blowups,
constraint blind spots. PASS/FAIL per rubric line with required fixes.

### Stage 3.5 — Validation pass (independent subagent, deeper-pipeline addition)
`research/07-validation-audit.md`. Re-fetches **every** load-bearing citation
behind the draft feature set (not a sample): claim still true? URL alive?
Number matches source? Any claim failing validation is struck or downgraded
to "unverified" in the synthesis — automatically, no debate.

### Stage 4 — Auto-correction loop (max 5 rounds)
FAIL from critic/validation → orchestrator issues targeted corrections to
the responsible stage (re-fetch, re-scope, or drop) → re-synthesis →
critic+validation re-check changed items + regressions.
Early exit on PASS. After round 5 without PASS, unresolved items escalate
to the owner as explicit decisions in the final deliverable — never
silently dropped. A round with no PASS-score improvement still counts
(no silent looping).

### Stage 5 — Final deliverable (orchestrator, owner review gate)
`FEATURE_SET.md`: prioritized set (ship / fast-follow / later / dropped with
reason + evidence link each), monetization recommendation with evidence,
updated `PLAN.md` milestone mapping, Decisions log. Owner reviews and may
send it back into Stage 4 with notes. Committed to git.

## Rubric (critic scores 0–5; pass ≥ 4 avg, ≥ 3 every line)

| Line | Weight | Fails when |
|---|---|---|
| Evidence quality | 30% | Load-bearing claims uncited, stale, contradicted, or **failed validation re-fetch** |
| Market fit | 25% | Features nobody demonstrably wants; top evidenced pain points unaddressed |
| Feasibility | 20% | Depends on nonexistent platform capabilities (esp. blocker/OMR on iOS/web/desktop) |
| Differentiation | 15% | Clone of a better-resourced incumbent with no wedge |
| Constraint fit | 10% | Violates user reality — or keeps a comfort constraint (no-ads/no-account) the evidence condemns, unchallenged |

## Auto-correction triggers (any stage)

- Dead/fabricated citation → author redoes with live fetches; validation strikes it meanwhile.
- Agent-vs-agent contradiction → critic adjudicates with fresh fetch; loser corrected.
- Platform impossibility → feature re-scoped per platform in synthesis.
- Exam-pattern change found → syllabus/OMR assumptions rebuilt from source.

## Files

`PIPELINE.md` · `research/01-05-*.md` (scans) · `research/06-critic-review.md`
· `research/07-validation-audit.md` · `FEATURE_SET.md` (final) · `PLAN.md`

## Outcome (2026-12-10)

Pipeline completed: rubric 2.6 → 3.55 → 3.75 → **4.00/5 PASS**; validation
77/77 (75 verified + 2 strikes applied) + delta 19/19. `FEATURE_SET.md`
**ratified by owner 2026-12-10 (ratify-as-is)** as the v2 spec.
