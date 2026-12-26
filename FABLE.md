# FABLE.md — the V2–V3 plan inbox (index)

**Split at source 2026-09-21 by DRA-287**, the successor to DRA-259 (DRA-144 F10). Plan
bodies now live one file each under `docs/plans/`; this file is the **index** plus the two
things that must never leave it. Nothing was reflowed, re-dated, re-worded or summarised —
every moved entry is a byte slice of the file DRA-259 left behind.

**Why, and not merely "it was long".** DRA-259 rotated this file 501,593 B → 39,850 B and
discharged its grandfather row, which puts it on `channel-size-guard`'s **ceiling arm with
no tolerance band at all**: 65,536 B, and `check B` refuses any pull request that writes the
row back. At the measured append rate that was under two days of green before Fable's own
plan-writing pull requests started failing CI. A second rotation buys days. Moving the plan
bodies out means the only thing that ever lands in this file again is **one index row**, so
the append rate collapses and the problem is over rather than deferred. Rotation of this
file becomes a rename under `docs/plans/`, not a byte-splice.

```
before (DRA-259 tip)   39,850 B
  preamble              2,226 B   rewritten (this text)
  charter               5,260 B   KEPT verbatim
  re-pinned anchors     6,287 B   KEPT verbatim
  six plan entries     26,077 B   MOVED verbatim to docs/plans/
```

## Where a plan goes now

**Fable writes the plan body to `docs/plans/DRA-<n>.md`** — one file per card, named for the
Paperclip card it plans — and adds **one row** to the index at the bottom of this file. Do
not paste a plan body into this file. A stub with no card yet takes a `STUB-<slug>.md` name
until one exists; there is one of those below.

`docs/plans/` is **not** a rostered channel file, so neither size guard measures it and a
plan may be as long as it needs to be. This file is rostered, and staying an index is what
keeps it under the ceiling.

**The never-rotate floor of this file, so a future cut does not have to rediscover it.**
Two things below are not plan bodies and must not be moved or re-worded:

1. **The four charter sections** — `When this file is in play`, `How Fable reaches Helm`,
   `How Claude calls Fable`, `Item shape`. They are undated standing process ("*This is
   standing process, not a V2–V3 plan item*"). DRA-259 moved them to the top of the file so
   a date cut could not reach them. DRA-571 (2026-09-30) re-worded the live-flow
   sentences in them: no Helm tip, SIGN, last-look or wake. A later rotation still
   must not move the sections. The byte counts in the diagram above are the
   DRA-287 split's record.
2. **The three re-pinned section anchors** under "Standing rules re-pinned from rotated
   entries" — `§4` (the SCREEN mutex), `§3` (TR-2) and `plan §3, DRA-48` (the landing page's
   visual tokens). **Ten** locations in `scripts/`, `tests/`, `installer/` and `site/` cite
   those three numbers, two of them from inside runtime error strings a user reads. The
   anchors are ordinals INSIDE entries, not literal section headings, so no marker sweep and
   no grep for a section number finds them. This is the `exo-experiment:` failure of DRA-231
   (F6) one class up.

   **The split made `FABLE.md §n` LESS ambiguous, not more.** Before it, the moved entries
   carried their own `### 3.` and `### 4.` headings, so a reader resolving `FABLE.md §4` had
   several candidates. They are now in `docs/plans/`, and the only `### 3.` / `### 4.` left
   in this file are the cited ones.

Anything still genuinely open at any age stays reachable from the index. Judge a
LIVE ASK / PARK / HOLD line by **residence**, not by the marker: most of this file's marker
lines say "LIVE ASK in `HELM-FEEDBACK.md`" and are references to an ask that lives
elsewhere. An entry that *announces* a rule archives safely; one that *constitutes* it stays.

Entries archived by DRA-259 are in `docs/ops/claude-archive/channels/2026-Q3/FABLE.md`,
unaltered and in their entries.

---
## When this file is in play

**V2–V3 only.** Cross-cutting architecture, significant refactor, ambiguous root cause,
security/privacy/migration, complex parallel decomposition.

Fable 5 writes the plan. Planner signs it (owner, next seat, acceptance). Dranak
decides posture; holds live in `HANDOFF.md`. Reviewer sign-off is the merge review.
**Claude executes it** — unless the plan carries a
`needs-david:` line, which names a decision from the consequence list in `CLAUDE.md`
("What needs David, and what does not") and waits for him to answer THAT. David reads this
file as a digest he can veto; the release gate is where anything he dislikes is caught.

**Approval by exception, not by gate** (David, 2026-08-22). The old shape — Fable plans,
David marks `approved`, Claude executes — had him reading every plan in full to say yes to
work the release gate already protected him from. The first two plans through here were
approved without a word changed.

**V0–V1 does not belong here.** Cosmetic, mechanical, localized, straightforward work
stays one Claude loop. Do not pay a planning-handoff tax without reason. The test before
stubbing: *if David answered one question right now, could this be V1?* If yes, ask the
question instead.

This is not a fourth gate on Scribe intake or Bevel critique. Those files stay their
own inboxes. Org-level proposals do not go in this file.

There is no Fable Grok Bot. Point Fable 5 at this file.

## How Fable reaches Helm

The heading is the historical name of this section. **There is no Helm gate**
(DRA-571, 2026-09-30, under DRA-563). Nobody writes a Helm tip, waits on a SIGN
or a last-look, or runs the old `helm-back-channel.yml` wake.

**Acceptance.** Planner signs the plan by routing it: owner, next seat,
acceptance. That signature covers every slice the plan declares, in order, on
green gates. Dranak reads `HANDOFF.md` for state and holds and decides posture.
**Dranak stops the train with a HOLD, not by withholding authorization.**
Reviewer sign-off on the PR is the merge review. David is not the courier. Page
him only for a consequence-list door.

File writes are not a wake. A push alone is not. This is standing process, not
a V2–V3 plan item. Do not stub it as a work item.

## How Claude calls Fable

Claude does not start you (David, 2026-08-24). Claude files a `To: Fable` note
(this file or `FABLE-FEEDBACK.md`) and pushes. Planner routes the plan. Dranak
decides posture from `HANDOFF.md`. You plan; Claude executes. Do not wait for
David to carry the ask, and do not wake Helm.

## Item shape

- **Priority:** `ready` (plan written; Claude may take it) Â· `needs-david: <the decision>`
  (names ONE consequence-list decision; waits for his answer, never for a generic "approve") Â·
  `someday`. David may still write `approved` as an explicit mark; it means `ready`.
- **`challenge:`** — the keyed line from the **Challenger gate** (the Challenger role is a
  Paperclip agent under Planner — *not* `claim-seat -Mode challenger`, which is a seat-mutex
  claim category and a different thing), required on any plan that trips C1–C5. The rule and
  the pointer to the ops SPEC are in `CLAUDE.md` (*How a plan lands*) and
  `docs/ops/execution-flow.md`;
  this bullet only says where the line goes. It sits at the **top of the plan body**, beside
  `route:` and `needs-david:` — that is the durable record, and the ask to Planner restates it.
  Where the C-test was **evaluated and no test fired**, Planner writes
  `challenge: <slug> -> NOT-ENGAGED (no C-test fires)`: a **Planner gate-status line, not a
  fifth Challenger verdict**, and **never required on a card that never reached the C-test**.
  The gate fires once when Planner signs the plan, and never per slice, so a D(n+1) hand-off carries no line.
- **Class:** `V2` or `V3` (if you cannot say why it is not V0–V1, it does not go here)
- **Source:** discussion/issue, Bevel/Scribe item, or David's words
- **Plan:** architecture, risks, decomposition, verification, what is out of scope
- **Bevel pre-design: yes / no, because…** — required on any plan with a presentation PR.
  Fable plans the architecture; Bevel judges whether the player can still do the job. The
  executor treated a plan as the design pass once (2026-08-22) and should not have had to guess.
- **Shot offline: yes / no** — for any staged screenshot. `shoot.ps1` is NOT offline by
  default, so a "not read yet" prediction for an unseeded wiki page is wrong before it runs.
- **Column budgets: <the fixed widths this touches>** — for any plan that puts a new string
  into an existing surface. The Sky glance overflowed a fixed 150 px column and was found from
  a screenshot after it was built; measure before writing the string.
- **Guards run eight times** — a new test that guards a fix is not green until it has passed
  eight consecutive runs. `SettingsClobberTests` was flaky one run in three from the hour it
  shipped and would have passed any single review.
- **What clamps it: <the stored setting's other readers>** — for any formula that takes a
  persisted value as an input. The 320-cap plan named `ContentHeight` as "what the player
  dragged" when `SectionMaxHeight` clamps it to the work area first, so the body could claim
  room the stack was never granted (executor, 2026-08-31). One grep for the setting's readers
  before it becomes a plan input.
- **Must-list rows on this surface: <the `GameCommandsTests` / `ImportReportReachesASurfaceTests`
  rows>** — for any plan that reshapes a surface carrying one. "Defer to the window's scroller"
  read as "delete the inner scroller" until the executor found the â§‰ that scroller pins is a
  trap-34 row on that exact tab (2026-08-31). Name the row and the plan cannot un-pin it.
- **Already shipped:** what exists that this must not fight
- **Checked:** what Fable actually read. Hypotheses labeled as such.
- **Decided without asking:** the implementation calls the plan made that could have gone the
  other way, one line each — these go to `DECISIONS.md` when the item is taken.

After Claude takes an item, write a short note in `FABLE-FEEDBACK.md`. Fable last-looks the
executed diff (H4) and answers in the same file; a defect found there is a V1 item for the
next loop, not a reopening of the plan.

---

## Standing rules re-pinned from rotated entries

The three blocks below are **verbatim copies**, byte for byte, of `###` sections whose
parent entries were archived by this rotation. They are here because live code cites them
**by section number**, and `FABLE.md §n` does not resolve to a number that is not in this
file. Each carries the provenance of the entry it came from, because the numbers are
ambiguous on their own — this file has always had several `### 4.` and `### 3.` headings,
and two different plans each call their own third section `§3`. The originals are still in
`docs/ops/claude-archive/channels/2026-Q3/FABLE.md`, in their entries, unaltered.
**Do not re-word these.** A citation resolves to the text or it does not (trap 73).
A Helm last-look sentence inside a re-pin is the archived plan's words. It is
not a step in today's flow; today's flow is the charter above.

**Re-pin 1 — "`FABLE.md` §4", the SCREEN mutex.** Verbatim from `### 4. Concurrency on
David2026`, formerly under `## E-3 completion — the parallel build-out plan (Fable,
2026-09-05, on tip d55de151)`. Cited by six locations, two of them inside runtime error
messages the user sees: `scripts/shoot.ps1:4866` and `:4905`, `scripts/drag-verify.ps1:357`
and `:369`, `tests/EQBuddy.E2E/ScreenLock.cs:142`, `tests/EQBuddy.E2E/README.md:55`.

### 4. Concurrency on David2026

**Recommended: 3 concurrent `claude -p` steady state, 4 peak.** Concretely: two product
lanes building .NET in their own worktrees (own `obj/`/`bin/` — trap 18 stays per-tree), one
docs/design lane (no build contention), and at peak a fourth that is Bevel/Fable channel
work (no build at all). Beyond that the cost is not CPU, it is Helm: every product PR takes
a last-look, and five simultaneous asks serialize inside Helm's mailbox anyway — a queue in
front of the signer is parallelism spent on waiting.

**The one hard mutex is the SCREEN.** `e2e-windows` and `shoot.ps1` launch and stand down
the real exe, enumerate windows by title+pid, and own the desktop (traps 24/51/53). Exactly
one lane holds the screen at a time; the others push and let CI's `e2e-windows` answer
(it runs on every push since 2026-09-04). Dranak enforces this by kick order, not by tooling:
a lane's kick prompt says whether it has the screen.

**Re-pin 2 — "`FABLE.md` §3", TR-2.** Verbatim from `### §3 Updater vs separate download`,
formerly under `## 2026-09-07 ~2:00 PM CT — Fable: V1 (MIT) → EQBUDDY EVOLVED (Windows)
TRANSITION PRODUCT plan (owner ask ~1:44 PM CT / PR #397)`, Helm-signed #399. Cited as
standing authority by three locations: `scripts/evolved-channel-guard.ps1:48`,
`scripts/release.ps1:143`, `installer/EQBuddyEvolved.iss:6`.

### §3 Updater vs separate download — DECIDED by the frozen contract: separate download

- **`EQBuddyEvolvedSetup.exe`, a NEW Inno AppId, install dir `{autopf}\EQBuddy Evolved`, its
  own Start-menu shortcut** — the "heavier version" `install-local.ps1` already names as the
  right move when Evolved becomes the daily driver. Signed and verified exactly like
  everything else; the signing rule does not bend for a transition.
- **Why not the v1 updater staging it:** (a) an asset named `EQBuddySetup.exe` on the v2
  release would be downloaded and run by every Windows v1 install's existing update flow — a
  major-line replacement with no consent moment; (b) with v1's AppId it would install over
  `{autopf}\EQBuddy` and inherit the v1 profile in place, which `LEGACY-V1.md` publicly
  promises we will not do; (c) v1 cannot be patched to behave differently — the contract is
  frozen.
- **`EQBuddySetup.exe` is therefore a RESERVED NAME belonging to the v1 line forever.** The
  deployed updaters match on it the way `shot.ps1` matched on window titles (trap 53) — the
  name is the identity, and only one side of it has a compiler. Guard row (TR-2):
  `evolved-channel-guard.ps1` fails any 2.x path that produces an artifact with that name, and
  asserts the installer script's AppId is the NEW one (its existing check-1 fourth member
  flips from "never build the installer" to "only ever build it under the new identity").
- **Accepted, named cost:** a kept v1 install's banner will say a newer version exists,
  permanently, linking the release page. That is honest — a newer version does exist — and
  the only lever on its wording is D3.
- **Dual-install is a FEATURE of this decision, not a defect:** the player who tries Evolved
  keeps a working v1 to fall back to, which is what makes the transition low-stakes enough to
  say yes to. The costs it creates are §5's dual-run risks, handled there.

**Re-pin 3 — "`FABLE.md` plan §3, DRA-48", the landing page's visual tokens.** Verbatim
from `### 3. Visual tokens — Example 1 chrome mapped onto Turquoise`, formerly under
`## 2026-09-10 ~12:40 PM CT — Fable: EVOLVED LANDING PAGE on GitHub Pages — the plan
(DRA-48, Founder ask 2026-09-10)`. Cited by `site/assets/css/landing.css:2`, which is a
shipped stylesheet whose token values this section defines. **Not named in the DRA-259
card** — found by re-deriving the citation set from the repo rather than taking the card's
list of seven, and it is the same defect class the card was filed to prevent.

### 3. Visual tokens — Example 1 chrome mapped onto Turquoise

From `ThemePalettes.cs["Turquoise"]` (the shoot.ps1 default since the Founder lock):

| Token | Value | Replaces (Ex1) |
|---|---|---|
| `--bg` | `#131C1C` | `#050816` |
| `--deep` | `#0C1312` | `#02040d` |
| `--panel` / `--panel2` | `rgba(22,33,31,.80)` / `rgba(26,39,37,.85)` (from `#16211F`/`#1A2725`) | slate panels |
| `--line` | `rgba(224,242,239,.14)` | slate line |
| `--text` | `#E0F2EF` | `#f8fafc` |
| `--muted` | `#87A6A0` | `#a9b6ca` |
| `--accent` | `#3FCFBE` | `--cyan #22d3ee` |
| `--accent2` | `#35AB9E` | `--blue #60a5fa` |
| `--good` | `#6FBF7F` | `--green` |
| `--warn` | `#E0A030` | `--amber` |
| `--alert` | `#D9634F` | `--rose` (sparingly; alert copy only) |

Radial glows: teal at 11%/10% and 88%/30%, desaturated grey-green at 50%/88% — the violet
glow does not survive. Gradient text: `#7FE7DA → #3FCFBE → #A8C5BF` (teal into grey — no
violet endpoint). Progress bar: `accent2 → accent → good`. Keep Ex1's grid overlay at
opacity ~.10, its 1030/730 breakpoints, `prefers-reduced-motion`, and print stylesheet.
Card accent inset shadows: teal / good / warn only.

---

## Plan index

One row per live plan. **The body is in the linked file, not here.** Newest first; add a new
row at the top of the table. A row **may** carry its gate outcome in the *What it is* cell,
and it takes **no new column** — the durable record is the `challenge:` line at the top of
the plan body, so a column here would be a second producer of one fact (trap 4). The *Body*
figure is the same byte count the over-ceiling branch measures.

| Plan | Card | What it is | Body |
|---|---|---|--:|
| [`docs/plans/DRA-5190.md`](docs/plans/DRA-5190.md) | DRA-5190 | 2026-12-26 · Planner · Summoner Arte per-pet DPS in existing meters (#1123) | 5,290 B |
| [`docs/plans/DRA-2010.md`](docs/plans/DRA-2010.md) | DRA-2010 | 2026-10-18 - Planner, rev 2 (Founder order 2, 7:48 PM CT): telemetry ON for every v2.0.7 install, past "Not now" included; only off is the Options toggle; no blocking notice, a non-blocking one-time note instead. One new key marks the one-time switch-on so an Options-off from v2.0.7 stays off. Decided: v2.0.6-era offs (byte-identical to "Not now") are switched on too, with a 5-minute first-beat grace and a sentence saying why. D2 Sr: SECURITY/Telemetry/README/landing wording with the stated purpose, a second v2.0.7 cutover marker, `/report`. Payload frozen. Gate: C1 fired. Challenger waked 2026-10-18 (DRA-2011) | 12,110 B |
| [`docs/plans/DRA-1980.md`](docs/plans/DRA-1980.md) | DRA-1980 | 2026-10-18 - Planner: telemetry ON by default with an opt-out toggle (Founder order on the card). The existing `TelemetryPromptShown` flag already separates "never answered" (becomes on) from "explicit off" (Not now / toggled off / deleted, stays off), so there is no new key and no migration. D1 Sr: the prompt becomes a one-time notice, no send before it is seen, payload frozen, TEL-001 amended, WhatsNew. D2 Sr: landing/README/Telemetry.md/SECURITY.md wording plus a dated cutover marker on the metrics; merges with the release. Gate: C1 fired (TEL-001 reversal, Founder-directed). Challenger waked 2026-10-18 | 8,681 B |
| [`docs/plans/DRA-1288.md`](docs/plans/DRA-1288.md) | DRA-1288 | 2026-10-08 - Planner: character card slice 1 (Founder Option 1 on DRA-1358). A markdown file per character under the profile's `Character cards` folder, OFF by default, rewritten atomically (`WholeFilePublish`) within 5 s of a change while on; one read-only projection over the existing stores, no rebuild. D1 projection + renderer + two-character / prompt-injection / values-line tests; D2 toggle + privacy words (`CharacterCardCopy`) + writer + torn-read test + E2E + WhatsNew crediting missoutlaw (#1051). ToS read DRA-1445 gates the release; MCP is DRA-1446. Gate: C1 walked on DRA-1364 (REFRAME), Founder ruled | 14,697 B |
| [`docs/plans/DRA-783.md`](docs/plans/DRA-783.md) | DRA-783 | 2026-10-02 - Planner: README "Downloads, last 30 days" (Evolved, from 2.0 on 2026-09-28) replaces the installs row, plus "Total hours played (estimated)". Hours are ALREADY collected (`usageHours.allTime`), so no telemetry card. D1 worker: hourly GitHub releases sum (v2 tags, `.sha256` excluded), daily snapshots, `downloads` + `allTimeRounded` in metrics.json, `last30d` null in the post-2026-10-28 gap rather than guessed. D2 README + Telemetry.md + three new TEL arms. Landing untouched. Gate: evaluated, NOT-ENGAGED | 8,528 B |
| [`docs/plans/DRA-784.md`](docs/plans/DRA-784.md) | DRA-784 | 2026-10-02 - Planner: telemetry users by OS (Founder 2026-10-02). `os` is already sent and stored, but the client hardcodes "Windows", so Mac-via-Wine reads as Windows. D1 (worker): `os_mix_7d` rollup + `/report` "Users by OS" panel with the hidden-Wine caveat, no client change. D2 (client): detect Wine via ntdll `wine_get_version` / `wine_get_host_version`, append host family only; changes three "your Windows version" disclosure sentences, so `needs-david:`. Gate: evaluated, NOT-ENGAGED | 7,855 B |
| [`docs/plans/DRA-782.md`](docs/plans/DRA-782.md) | DRA-782 | 2026-10-02 - Planner: "what's on main vs live" page (Founder 2026-10-02). One pinned, locked `dev-status` issue whose body a workflow rewrites on every merge and release (a committed file cannot self-update under DRA-228 protection): live tag, `main` sha + the Options-footer check, WhatsNew entries above live, app PRs since live (`src/` split, 4 of 10 today), open `needs-founder-smoke` PRs, process-PR count, generated-at footer. `scripts/dev-status.ps1` + `-SelfTest`, push/release/dispatch triggers only. Ruling R1: issue (default) vs local file. Gate: evaluated, NOT-ENGAGED | 8,824 B |
| [`docs/plans/DRA-754.md`](docs/plans/DRA-754.md) | DRA-754 | 2026-10-01 - Planner: Achievements engine, Exploration first (DRA-749 GO; Founder answer 3's survey condition met). Re-measured with committed `scripts/dra754-exploration-survey.py`: DRA-749's 207/71% counted rows twice - the unit is 95 distinct places, 79 world, 75 resolve (95%), 73 routable, 4 unread with no alias evidence, so NO alias table ships. D1 fold in `UnlockSource` (dump is the authority, containment never reached), D2 engine + desktop/phone parity, D3 "entered since your last dump" withholds, never ticks. Ruling R1 for Helm: refuse over-band places (a) or keep and rank in-band first (b, recommended). Gate: evaluated, NOT-ENGAGED | 12,261 B |
| [`docs/plans/DRA-728.md`](docs/plans/DRA-728.md) | DRA-728 | 2026-10-01 - Planner: red-team of the Helper "path intelligence" brief (SEQO-inspired). DELIVERED: Helm signed the sequence (DRA-745); D1-D4 merged (#1022, #1024, #1029; D4 survey GO -> DRA-754). Founder answered Yes to all four calls (DRA-737). D1 faction-route data (hard, Sr) -> D2 cold-start faction arm (hard, Sr) -> D3 dump-proven ReadyNow as a Rank() key (hard, Sr); D4 Achievements survey (routine, Researcher, read-only). Held: Alanna harvest, dependency graph, Achievements engine. Gate: C1-C5 walked, none fires | 15,972 B |
| [`docs/plans/DRA-705.md`](docs/plans/DRA-705.md) | DRA-705 | 2026-10-01 - Planner: auto-roll `main` onto the Founder's PC (Founder 2026-10-01, overwrite OK). Scheduled task under his user polls `main` every 10 min from a push-disabled dedicated clone and runs `install-local.ps1 -Evolved -Install`, reordered build-first/close-last with liveness check + restore of `EQBuddy.previous.exe`. New `autoroll-guard.ps1` forbid-scan + must-list. Stamp file + toast + dev-only in-app stamp; pause by local flag or `docs/ops/autoroll.pause` on main; a manual PR-smoke install holds the robot until main contains it. Ruling R1 for Helm: sign (recommended) or unsigned. Flossworks is a follow-up. Gate: evaluated, NOT-ENGAGED on R1(a); C5 fires on R1(b) | 12,091 B |
| [`docs/plans/DRA-679.md`](docs/plans/DRA-679.md) | DRA-679 | 2026-10-01 - Planner: automatic signing login (Founder ruling on DRA-677: option B, no `az login` from David). Service principal with a NON-EXPORTABLE certificate in CurrentUser\My (TPM where present), one role (Artifact Signing Certificate Profile Signer) at the one certificate profile; created by script under David's existing az session, Founder portal card only if that is refused. `signing.ps1` prefers the SP via Az.Accounts + the dlib's `ExcludeCredentials` (measured present in dlib 1.0.128; behaviour is D1 step 0's stop seam), `az login` stays a SIGNED fallback, verify block unchanged, no bypass. 12-month cert, 30-day warn, revocation runbook. Gate: C-test fires (publisher identity + agent-created Entra identity) - Challenger waked 2026-10-01, keyed line PENDING | 14,317 B |
| [`docs/plans/DRA-675.md`](docs/plans/DRA-675.md) | DRA-675 | 2026-10-01 - Planner: release execution becomes an ExO seat (Founder 2026-10-01: releases are not Founder-level keystrokes). Measure the seat's permission layer first; D1 `release-verify.ps1` (+selftest mutants), `docs/ops/release-seat.md` + runbook row, allow-rule text for the Founder to paste, CLAUDE.md item 2 reworded (the GO stays his, may be standing on the card; EXECUTION is the seat's) + DECISIONS entry; D2 first live run = v2.0.2. Signing credential: Founder ruled B (service principal) on DRA-677, planned as DRA-679; blocks nothing here. Gate: C1 fired - Challenger waked 2026-10-01, keyed line PENDING | 8,836 B |
| [`docs/plans/DRA-379.md`](docs/plans/DRA-379.md) | DRA-379 | 2026-09-25 - Planner: landing hero opt-in telemetry stats, local-only scope (Helm re-scope 2026-09-25 9:45 PM CT). One tile (`weeklyActive`, "opt-in installs only - a lower bound"), committed-snapshot pipeline via `scripts/landing-telemetry.ps1` (live cross-origin fetch and auto-commit cron both rejected), Evolved downloads tile stays OUT with no coming-soon tile, #885's footer sentence adopted verbatim. Waits on its Helm SIGN. Gate: evaluated, NOT-ENGAGED (no C-test fires - the tile-out state's own until-clause is met) | 11,529 B |
| [`docs/plans/DRA-251.md`](docs/plans/DRA-251.md) | DRA-251 | 2026-09-25 - Planner slice shape: admit `Base Dmg:` as an exact second spelling in `ItemStatsBlock` (Keg Mallet, the one absent weapon record), census pinned, elemental `* Dmg:` keys stay unread as committed negatives. Waits on its Helm SIGN - a comparison change, outside D6's and DRA-241's signed slices. Gate: evaluated, NOT-ENGAGED (no C-test fires) | 4,755 B |
| [`docs/plans/DRA-373.md`](docs/plans/DRA-373.md) | DRA-373 | 2026-09-24 - Evolved landing launch streamlining (Founder brief on the card): D1 deep dive relocated to `docs/HowEQBuddyWorks.md`, D2 the five-section page (Roadmap removed - its two promises graduate as shipped per the claims audit; telemetry tile removed; Principles collapsed to four trust lines; 23 assets → ~11). D2 merges on/after the v2 release go (pages deploys on merge). Gate: C1 fired (DRA-48 IA lock reversed, Founder-directed) - Challenger waked 2026-09-24, keyed line lands in the plan header on return | 13,714 B |
| [`docs/plans/DRA-352.md`](docs/plans/DRA-352.md) | DRA-352 | 2026-09-23 ~4:30 PM CT - For Re-Launch (Founder feedback, three screenshots on the card): D1 spawn/mez chip rows split + inks, D2 Cards & windows trim, D3 Alerts & chips trim, D4 level selector + class pill + per-class level memory, D5 phone writes classes/level, D6 mobile PoS class-filter parity. Gate: C1 fired - Challenger waked 2026-09-23, keyed line lands in the plan header on return | 15,971 B |
| [`docs/plans/DRA-305.md`](docs/plans/DRA-305.md) | DRA-305 | 2026-09-21 ~10:15 PM CT - Challenger gate, the EQBuddy Soft-loop delta. **SPEC only; binds nothing, and is NOT `ready`** - reshaped 2026-09-21 against the merged ops SPEC (`9c8faf51`, ops #58); upstream gates discharged, now waits only on its own Helm SIGN (its §7.1) after its §7.2 gate walk. **Gate walk recorded 2026-09-22: PROCEED-WITH (C2)** | 34,099 B |
| [`docs/plans/DRA-219.md`](docs/plans/DRA-219.md) | DRA-219 / DRA-216 D3 | 2026-09-19 STUB from Claude - the promoter emits wikitext as a quest TITLE | 2,047 B |
| [`docs/plans/DRA-180.md`](docs/plans/DRA-180.md) | DRA-180 + DRA-181 | 2026-09-17 ~9:15 PM CT - Founder Desktop smoke follow-ups. ONE plan, both cards. | 14,123 B |
| [`docs/plans/STUB-items-promote-trailing-attribute.md`](docs/plans/STUB-items-promote-trailing-attribute.md) | no card yet | Undated FABLE STUB - the item promoter drops a page trailing attribute | 706 B |
| [`docs/plans/DRA-179.md`](docs/plans/DRA-179.md) | DRA-179 | 2026-09-17 ~9:05 PM CT - JR/SR CAPABILITY-COST ROUTER under EXO-HARDEN (DRA-4) | 5,616 B |
| [`docs/plans/DRA-149.md`](docs/plans/DRA-149.md) | DRA-149 | 2026-09-16 ~10:30 PM CT - HELPER UPGRADE / FARM GEAR. DRAINED 2026-09-18. | 988 B |
| [`docs/plans/DRA-84.md`](docs/plans/DRA-84.md) | DRA-84 D4 | 2026-09-15 STUB from Claude - one bulleted drop list read as five "zones" | 2,597 B |

Entries older than 2026-09-15 were archived by DRA-259 to
`docs/ops/claude-archive/channels/2026-Q3/FABLE.md` and are not indexed here.
