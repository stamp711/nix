---
name: pyramid
description: >
  Multi-agent Pyramid verification and rebuilding loop for complex technical explanations and articles, pairing a live prose draft with a compact live point tree. Manual invocation only: load only when the user explicitly asks for `pyramid` or `/pyramid`.
disable-model-invocation: true
# Design conversation (agy): e6692bff-a6b0-4c93-9731-2b745ada1c07
---

# Pyramid: Problems and Methods for Explaining Complex Technical Work

When invoked on a technical topic, question, or existing draft, run the five-step multi-agent loop below:

1. **Announce both live files first:** Pick or confirm paths for the **prose draft** and the **live point tree** (creating a scratch directory for intermediate review sheets and helper scripts), report both live paths immediately so the human can watch updates and send feedback at any time, and on Markdown prose drafts record or append `<cli>:<session-id>` (with no space after `:`) under `agent_sessions` in top YAML frontmatter whenever the session ID is verifiable from prompt or environment metadata.
2. **Confirm open parameters briefly:** Use the user's stated minimum time target and target detail depth; if unspecified, state a sensible default minimum time target (or ask when ambiguous) and let human feedback steer overall depth.
3. **Use real multi-agent separation and staged zoom:** Run blank-session and repo-aware passes in separate subagents or external agent sessions, passing full workflow rules without condensing them into lossy summary checklists and re-reading `SKILL.md` after context compaction. Include Step 1's recall-and-pitch-filter pair, combine distinct-vantage top-down anchor-first variations (reading code and specifications directly in fresh chats) with de-ordered bottom-up re-clustering across tree-only outline rounds on hard restructures, run parallel section-scoped `Step 3 -> Step 4 -> Step 3` passes plus a full-draft merge check before clean stop on long drafts, and maintain deterministic scratch helper scripts for heading-stripping, headings-only views, multi-level zoom, and the four sheet bookkeeping checks.
4. **Clarity, concrete anchors, and honest tone without bloat:** Keep nodes, headings, and sentences to one clear idea, ground complex or deep sections in a small concrete anchor tested by bounded-sketch spillover and opening-anchor attachment, challenge obviousness phrases as skepticism triggers, state only earned causality and exact factual boundaries, apply the shorter-tie rule on equal coverage and depth, and reserve length for load-bearing structure and concrete proofs on tricky logic.

---

Assumed: coding agents (AI software assistants), Markdown, YAML, regular expressions (regex), and SHA-256 hashes.

One-pass explanations from a coding agent's session memory break down on subtle logic and hide flaws that stall cold readers (fresh readers with no shared session context). For explanations of complex code, bugs, algorithms, or designs where misunderstanding is costly, a five-step multi-agent loop verifies and rebuilds drafts outside writer session memory.

## 0. Clear, trustworthy technical writing

Clear, trustworthy technical writing pairs two halves: a sound point tree and verified leaf paragraphs. A **point tree** is the hierarchy of single-idea points that organizes ideas beneath linear prose. **Leaf paragraphs** are its bottom-level paragraphs, carrying accurate, self-contained detail.

### Sound point trees

Beneath flat prose, a sound point tree pairs two elements: a **single-idea hierarchy** and, on complex sections, a **concrete anchor** (a small baseline model of roughly two to five concrete parts, states, or constraints).

#### Single-idea hierarchy

A single-idea hierarchy organizes single-idea units into governed siblings and subordinate examples.

An upper node in a point tree states one concrete, checkable point, concept role, or step short enough to hold in working memory. Headings, leaf paragraphs, and sentences follow the same single-idea discipline at their own scale. Each heading names one familiar concept for its section, free of multi-item lists or lower-level details. Each leaf paragraph makes one short point in direct sentences. Each sentence carries one main step, with caveats moved into follow-up sentences and unneeded details left out. Any paragraph or section (a block) too vague or packed to state as one simple point holds no defined idea, leaving readers unable to judge how it links to neighboring points.

Each parent summarizes and governs ordered siblings through one shared relationship:

- **Breakdown:** The parent names one whole, and its children divide it along one **MECE** (Mutually Exclusive and Collectively Exhaustive) axis with no overlap or gaps.
- **Step-by-step chain:** Each point picks up the previous concept or state and advances it one step (`A -> B`, `B -> C`).
- **Symmetric contrast:** The parent states a difference or trade-off, and child points compare options across the same criteria.

Concrete examples nest subordinately beneath the single point they illustrate, outside its sibling list. Removing an example leaves that main point standing, confirming it is subordinate.

#### Concrete anchors

Complex sections ground rules, optimizations, and categories in a small concrete baseline anchor placed in opening lines using one of three forms:

- **Spatial or component map:** Tangible modules, boundaries, or memory regions where data lives.
- **Baseline state timeline or data flow:** Key state variables tracked across one simple baseline pass before edge cases and optimizations.
- **Governing constraint:** One central bottleneck or invariant that drives the mechanisms below.

Three attachment rules keep child blocks tied to that anchor across zoom levels. Each child block attaches directly to one already-placed anchor element. When a deep section zooms inside one component or boundary where the outer model loses resolution, its opening lines set a fresh local anchor for the inner parts. Minor independent caveats and peripheral scope limits nest subordinately beneath the single point they bound so one peripheral detail does not break a clean concrete anchor.

### Trustworthy leaf paragraphs

A sound point tree still fails cold readers if its leaf paragraphs leak unstated assumptions, distort depth, drift from code, or posture for authority. Self-contained leaf paragraphs define non-trivial terms and derive non-obvious numbers without relying on private writer memory. Detail matches logic difficulty, keeping routine code brief while giving subtle rules full explanation. Claims reflect how the real code and its boundary conditions behave. Prose keeps a matter-of-fact tone stating only supported causes and factual boundaries, free of hype, false-obviousness claims, or stacked counts of unintroduced categories.

## 1. Why one-pass workflows fail

One-pass workflows from active session memory break point-tree structure, corrupt technical leaves, and slip past naive post-writing checks.

### One-pass drafting failures

A draft can hold accurate paragraphs under a broken outline, or a valid outline undermined by leaky leaf prose. One-pass drafting typically breaks at both levels.

#### Point-tree structure failures

One-pass drafting breaks point-tree structure in three ways: violating Barbara Minto's Pyramid Principle, freezing stale outlines, and creating **unanchored patchwork**. Minto's Pyramid Principle structures prose top-down as a point tree, while unanchored patchwork groups rules under abstract topic labels with no concrete baseline model.

First, one-pass drafting breaks Minto's Pyramid Principle across four operational dimensions:

- **Unit clarity fails:** Locally true blocks sit under generic bucket headings like "Overview", "Architecture", or "Details" that summarize nothing. Headings and sentences also lose single-idea focus when they pack multi-item lists, lower-level mechanics, or stacked caveats.
- **Conclusion first and vertical support fail:** Drafts dump unfocused blocks or walls of low-level code before stating governing points, leaving children misaligned with their parent.
- **MECE grouping fails:** Sibling lists mix categories, overlap across branches, or silently omit required cases.
- **Logical order fails:** Points spill out in memory-recall order with sudden jumps and dropped logical links.

Second, appending new prose in one-pass follow-up edits leaves stale outlines frozen in place, even when deeper details contradict earlier sections.

Third, separate from Minto's Pyramid rules, unanchored patchwork appears when complex sections group rules and optimizations under abstract topic nouns like "Authorization", "Notifications", or "Synchronization" without placing a concrete baseline anchor or re-anchoring on zoom. Even when those topic labels pass a surface MECE check, three patchwork failures emerge:

- **List-disguised parent nodes:** Upper points merely enumerate their child topics without expressing one shared baseline model.
- **Cold-spawned sibling subjects:** Child blocks introduce unrelated subjects through additive transitions like "In addition..." or "Separately..." without attaching to an element placed in the opening lines.
- **Cross-branch concept ping-pong:** Separate sibling branches re-explain the same underlying object or state variable.

#### Technical leaf failures

Even under a valid outline, one-pass leaf prose breaks across four technical dimensions: session-memory leaks, upside-down depth, code drift, and fake-authoritative tone.

First, session-memory leaks assume cold readers already share the writer's working code and vocabulary:

- Code symbols, acronyms, and variables appear with no introduction.
- Ordinary words carry hidden technical meanings without warning, such as "lookahead" meaning a fixed count of upcoming items checked before a choice.
- Colliding terms reuse one word for two distinct concepts, or one value switches names halfway through.
- Hardcoded values (magic numbers) appear with no math deriving where they came from.
- Patch-history chatter recites recent code edits before explaining how the current system works.

Second, upside-down depth flips detail level backward. Complex systems mix simple glue code (connecting code that only passes data between steps) with subtle, bug-prone rules. Casual drafting pads that glue code with filler or lists of what it does not do while glossing over tricky logic in one vague summary line.

Third, code drift turns stale memory or unchecked assumptions into fluent prose that omits edge cases or misstates how the real code behaves.

Fourth, fake-authoritative tone introduces puffery into technical prose. Writer models claim one choice forces another when the two are independent, add dramatic hype intensifiers, or stack counts of unintroduced items in openings and headings. They also insert false-obviousness phrases ("obviously", "clearly shows", "directly visible from Figure X"). That presenter wording often covers a skipped derivation or an unproven claim, and often signals a backward outline that dumps a raw diagram or catalog before its governing point.

### Blind spots in naive checks

Fluent next-word drafting gives a single-session writer no warning while writing. Three common post-writing checks miss those same gaps because they preserve private context, review under loose prompts, or inspect only surface text:

- **Self-review:** The writer still holds missing facts in session memory and silently fills the exact gaps that stall cold readers.
- **Careless second agents:** Reviewers sharing writer chat history miss the same unspoken assumptions. Unconstrained fresh reviewers often excuse early gaps using later text. Under binary yes/no rubric prompts, reviewers readily rationalize abstract topic labels as concrete anchors and wave generic bucket headings and surface-MECE patchwork splits through.
- **Surface text scripts:** Markdown regex and word-count scripts check only surface traits like line length or punctuation. Blind to meaning, they miss logic gaps while pushing writers to distort plain prose around rigid counts.

## 2. Five-step verification method

Paired live files updated in place every round and five ordered steps fix structural and technical flaws outside writer session memory.

### Paired live files

Updating both live files in place exposes progress to the human and separates structural audits from readable prose. At startup, the loop announces both paths (the prose draft and the live point tree). Before the first audit, it seeds both from an existing draft by extracting its initial point tree, or builds both from verified code facts. On Markdown prose drafts, startup records or appends `<cli>:<session-id>` (with no space after `:`, such as `agy:<id>`) under an `agent_sessions` list in top `---` YAML frontmatter so readers can trace or resume prior sessions. Agents log that entry only when the session ID is verifiable from prompt or environment metadata, omitting it whenever unknown.

The live point tree holds a compact, mind-map-style outline of short points, concepts, or steps (about 6 to 15 words each) with body prose removed. That outline supports quick flow checks, cheap outline comparisons, and prose-to-tree audits. The prose draft uses short, calm single-concept headings and conveys the tree's logic without matching it word for word. Audit passes still inspect its individual paragraphs and sentences.

### Five-step loop

Across both live files, Steps 1 and 2 define the structural and technical checks. Step 3 audits across scales to pick at most three top-impact problems, and Step 4 repairs each at its matching scale. Step 5 repeats the loop, enforces quality guards, and maintains those checks across rounds.

#### Step 1: Pyramid recall and filtering

Step 1 builds the structural check set by pairing two blank-session agents (fresh agents with no prior chat or repository history) to recall and filter Barbara Minto's _The Pyramid Principle_. It then combines that filtered checklist with the concrete-anchor and patchwork checks for complex sections. The first agent recalls Minto's _The Pyramid Principle_ freely from training data so a narrow prompt summary does not bottleneck its logical checks. Paired with single-idea rules across nodes, headings, and sentences, free recall yields four operational check groups:

- **Governing point and simplicity:** Flag any block lacking one concrete, checkable point (such as an empty topic label, stuffed multi-item heading, or stacked-caveat sentence) before judging its links.
- **Vertical summary alignment:** Read upward, child points add up directly to the parent. Read downward, they answer its natural "Why?" or "How?" question at the right detail level (high-level ideas before full code).
- **Same-kind MECE grouping and item placement:** Group siblings along one axis and test where each required concept fits. Any item fitting nowhere, fitting two buckets, or barely fitting exposes a flawed split.
- **Logical ordering:** Verify siblings follow an unbroken deductive chain (premise to conclusion with no skipped links) or one explicit inductive sequence (time or cause order, structural parts order, or ranked importance).

The second blank-session agent applies a **subtractive pitch filter** to that recalled checklist. It keeps the structural and logical checks across scales and drops only consulting-pitch rhetoric, including full-claim prose headings, persuasive pitch framing, and forced causal theses on neutral technical setup or breakdown sections.

#### Step 2: Extensible technical checks

Step 2 adds an extensible suite of domain-specific technical checks to Step 1's structural rules, starting with four core checks covering cold-reader clarity, matched depth, code accuracy, and honest tone.

##### Technical Check 1: Cold-reader clarity

Technical Check 1 keeps non-trivial terms, derived numbers, value names, and the system baseline self-contained for cold readers without parenthetical stuffing:

- **Prerequisites:** Put only genuine background prerequisites in one short, optional Assumed header line at the top, omitting large symbol glossaries.
- **Plain roles first:** Drop incidental code symbols unused later and state their roles in plain words to avoid cascading inline definitions.
- **Term definitions:** Explain every remaining symbol, acronym, variable, or ordinary word with a hidden technical meaning at or before first use. Group batches of parallel terms into compact bullets or a table.
- **Numbers, names, and baseline:** Derive non-obvious numbers at or before first use, keep one consistent name per value, and explain how the current system works before proposed changes.

##### Technical Check 2: Matched depth

Technical Check 2 right-sizes per-block detail, concrete walkthroughs, and conciseness while leaving overall document depth human-steered.

###### Consistent local depth

Inside each block, match detail depth to logic difficulty at one consistent level. Put core ideas before full code, and trim filler or lists of what simple glue code does not do. Move deeper mechanics into subordinate blocks so high-level architecture stays separate from low-level byte details. Focus prose on how and why mechanisms work. Place exhaustive field or flag catalogs in compact tables, and drop unneeded trivia.

###### Concrete numeric walkthroughs

Tricky, bug-prone logic requires a concrete numeric walkthrough from a naive baseline through a breaking case to the minimal fix. Add short aids (plain analogies, short pseudocode, timestamp traces, or simple pipeline sketches) whenever prose gets dense.

**Worked example: `acquire(now)` storage rate limiter.** This function paces storage reads on a bandwidth-limited link against two hidden timing hazards: jitter (unpredictable wake-up delay) and idle bursts (backlogged read floods after a quiet pause). Concrete numbers expose both bugs:

- `now`: the current timestamp in nanoseconds (`ns`).
- `128 KiB`: the size of each read (`1 KiB = 1,024` bytes, so `128 * 1,024 = 131,072` bytes).
- `40.96 GB/s`: the link bandwidth (`1 GB = 10^9` bytes and `1 s = 10^9 ns`, so the `10^9` factors cancel to `40.96` bytes per nanosecond).
- `slot_ns`: the required spacing between read starts (`131,072 / 40.96 = 3,200 ns`).
- `next_slot`: the scheduled start timestamp for the next allowed read. `acquire(now)` sleeps until `next_slot` whenever `now < next_slot` and starts a read right away whenever `now >= next_slot`.

A typical one-pass summary hides both hazards behind unexplained jargon and magic numbers. It reads: "`acquire()` uses a lookahead `next_slot` of `3,200 ns` with clamping so reads stay even under jitter and idle periods." That line leaves `3,200 ns` underived, treats "lookahead" as obvious, omits throughput loss from late wake-ups, and buries the idle burst inside "with clamping".

Resetting `next_slot` from wake-up time locks in every jitter delay and loses about `18%` throughput at `700 ns` jitter. A read starts at `10,000 ns` and sets `next_slot = 13,200 ns`. A naive rule resets `next_slot` from wake-up time (`next_slot = now + slot_ns`). Waking `700 ns` late at `now = 13,900 ns` stretches the read gap to `13,900 - 10,000 = 3,900 ns`. Resetting `next_slot` to `13,900 + 3,200 = 17,100 ns` locks in that `700 ns` slip so the next read cannot recover it. When wake-ups repeatedly run `700 ns` late, the link wastes `700 ns` out of every `3,900 ns`, losing about `18%` (`700 / 3,900`) of throughput.

Advancing from the schedule (`next_slot = next_slot + slot_ns`) recovers the full `700 ns` jitter delay. On the late wake-up at `13,900 ns`, that rule sets `next_slot = 13,200 + 3,200 = 16,400 ns`. That shrinks the next read gap to `16,400 - 13,900 = 2,500 ns`, keeping average link rate on target.

That same schedule-advance rule breaks after a quiet pause by unleashing a `301`-read flood. Starting from `next_slot = 13,200 ns`, suppose the caller pauses `960,000 ns` and returns at `now = 973,200 ns`. Because reads start right away while `now >= next_slot`, `960,000 / 3,200 = 300` catch-up calls run back-to-back until `next_slot` reaches `973,200 ns`. One more call at `973,200 ns` starts right away and pushes `next_slot` to `976,400 ns`, unleashing `301` reads in an instant flood.

Clamping (capping) how far `next_slot` can lag behind `now` with `burst_cap = 3,200 ns` (one slot) fixes both breaking cases. Re-reading the nanosecond clock (`read_clock()`) after sleep keeps `now` current so clamping still caps the burst if a sleep stalls longer than one slot:

```text
acquire(now):
    if now < next_slot:
        sleep(next_slot - now)
        now = read_clock()
    next_slot = max(next_slot, now - burst_cap) + slot_ns

# Late wake-up (now = 13,900, next_slot = 13,200, burst_cap = 3,200):
#   max(13,200, 13,900 - 3,200 = 10,700) + 3,200 = 16,400 ns -> full 700 ns delay recovered.
# Quiet pause (now = 973,200, next_slot = 13,200, burst_cap = 3,200):
#   Call 1: max(13,200, 973,200 - 3,200 = 970,000) + 3,200 = 973,200 ns (runs read 1).
#   Call 2 at 973,200: now >= next_slot, so it runs read 2 and sets next_slot = 976,400 ns.
#   Call 3 sleeps until 976,400 ns -> 2 reads total, stopping the 301-read flood.
```

###### Post-verification compression

Post-verification compression trims verified boilerplate while keeping concrete walkthroughs like `acquire(now)` intact. Verifying low-level code stays separate from dumping all verified detail into final prose. Once verbose passages (simple glue code, boilerplate narration, field trivia, or unneeded taxonomy labels) check out against real code, compress them locally into plain points and direct causal sentences. Whenever splitting dense sentences, trim minor details so total draft length stays bounded. Re-verify cold-reader clarity and code accuracy afterward, preserving concrete numeric proofs wherever naive logic fails on subtle timing, boundary, concurrency, or math rules.

**The shorter-tie rule:** Whenever two versions preserve the same target detail depth, verified facts, edge cases, and required walkthroughs, keep the shorter, easier-to-read version.

###### Human-steered overall depth

Overall target depth depends on the task and audience. Because no fixed check holds a universal detail ceiling, human feedback steers overall depth whenever the prompt leaves it open.

##### Technical Check 3: Code accuracy

Technical Check 3 verifies formulas, boundary conditions, and behavioral claims directly against the real codebase and specifications. When the human supplies an explicit concept list (topics the draft must cover), Check 3 checks each listed item too.

##### Technical Check 4: Honest tone

Technical Check 4 enforces matter-of-fact prose when writer models drift toward executive posturing:

- **Earned causality only:** Assert causal necessity ("A forces or dictates B") only when A leaves no other valid design choice. Describe independent design axes or trade-offs plainly without invented causal glue.
- **Plain boundaries without hype:** Replace dramatic intensifiers and sweeping guarantees ("ironclad", "eliminates all risk") with the exact factual boundary of what the mechanism does and does not guarantee.
- **Single-axis breakdowns without authority counts:** Introduce one clear classification at the parent node where it divides its children. Flag openings or headings that stack counts of unintroduced categories ("three planes, five layers, four tiers") to sound authoritative.
- **Skepticism trigger on obviousness phrases:** Treat obviousness and confidence phrases ("obviously", "clearly", "as directly seen in Figure X") as a targeted verification trigger. Check whether the claim follows from prior premises or the cited figure or table with no skipped steps. Also check whether referencing an earlier diagram, table, or catalog masks a backward outline that dumped raw details before its governing point. Strip the presenter filler even when the claim and ordering hold.

#### Step 3: Multi-agent review and defect selection

Step 3 turns Step 1's structural checks and Step 2's technical checks into a ranked list of at most three problems to fix next. It combines role-split multi-agent review passes with deterministic helper scripts (scripts that always produce the same output for the same input), then pools hash-matched findings to select the highest-impact fixes.

##### Multi-scale review passes

Three review passes split review across prose, outline, and code scales by pairing blank-session agents with repo-aware agents (agents carrying repository files, code, and prior-round history). Blank-session agents read cold to surface unspoken leaps, while repo-aware agents check subtle code rules and real edge cases. Each pass logs findings on its own **structured review sheet** (a fixed-field log recording hashes, defects, and block numbers) tagged with current file SHA-256 hashes. Those passes cover the whole file on short and medium drafts, or run across collapsed outlines and individual branches on long drafts.

###### Role-split passes

The three passes run in order from heading-free prose to tree structure to real code:

**Pass 1 (blind bottom-up -> Sheet 1):** A blank-session agent audits individual paragraphs and sentences cold before rebuilding each block's one-line point, a step called **reverse outlining**. To keep that pass blind, helper scripts withhold the live point tree, strip YAML frontmatter, titles, and Markdown headings while keeping any Assumed line, and stamp the heading-free text with the prose draft's SHA-256 hash.

Pass 1 reads literally without guessing writer intent. It flags vague sentences, stacked caveats, stray filler, parenthetical-stuffed paragraphs, hype or unearned causal rhetoric, overpacked blocks, and blocks lacking one concrete point. It also treats obviousness and confidence phrases as skepticism triggers, testing whether each claim follows from prior text alone and flagging unproven leaps or presenter filler. It then groups valid points upward on Sheet 1 while logging prerequisites, comprehension gaps, and each term's brief plain definition alongside its first-use and explanation block numbers.

**Pass 2 (revealed-tree Pyramid and headings-only -> Sheet 2):** A second blank-session agent compares Sheet 1's unaltered rebuilt outline, the prose draft, and a body-stripped **headings-only view** against the live point tree. Extracting all Markdown headings side by side catches multi-item stuffing, lower-level details in upper headings, undefined terms, uneven sibling abstraction, generic bucket labels, and pitch-sentence phrasing.

Pass 2 checks tree fidelity, filtered Pyramid logic, Check 4 tone, and two concrete-anchor tests before stamping Sheet 2 with both live-file hashes:

- **Tree fidelity and grouping:** Flags dropped or contradicted points and multi-branch sections flattened into long ungrouped paragraph walls.
- **Filtered Pyramid rules and deletion test:** Applies Step 1's filtered Pyramid checklist across bidirectional vertical and sibling logic (MECE grouping and explicit order). Reading upward catches bare parts lists like "Parser", "Scheduler", and "Storage"; reading downward catches single-path walkthroughs omitting error handling or concurrency, plus skipped deductive steps. It also runs the **deletion test**, flagging blocks whose removal leaves parent logic, cold-reader clarity, and required numeric proofs intact.
- **Check 4 tone and backward references:** Applies Check 4's tone, authority-count, and obviousness rules. It inspects backward references ("as seen in Figure X", "as Table X shows") to flag outlines that place a raw diagram, table, or catalog before its governing point.
- **Bounded-sketch spillover test:** On complex multi-rule sections and deep sections where an outer anchor is too coarse for inner parts, replaces binary yes/no anchor rubrics with a capacity-bounded constructive sketch check. Pass 2 maps each child block onto one sketch of at most four or five concrete objects, states, or baseline steps. Banning catch-all boxes ("Other", "Management", "Extensions") leaves unmapped children visible as floating islands. Short single-point blocks, simple contrasts, and child sections already attached to a placed parent anchor need no separate sketch.
- **Opening-anchor attachment check:** On those complex and deep sections, checks that opening lines place concrete anchor elements up front and each child attaches directly to one placed element. It flags cold-spawned sibling subjects with additive transitions, list-disguised parent nodes, and cross-branch concept ping-pong, while letting minor independent caveats nest subordinately beneath the point they bound.

**Pass 3 (code-skeptic -> Sheet 3):** A repo-aware agent with codebase and specification access logs three checks on Sheet 3. First, it audits code accuracy, subtle rules, and earned design causality. It challenges confident and obviousness claims directly against real code, hardware rules, or raw diagram and table contents. Second, it checks completeness across complexity-matched local depth (with no universal detail ceiling), custom domain checks, and explicit concept-list coverage. Third, because Pass 3 carries prior-round context, it optionally inspects recently edited passages and their neighboring seams for fresh drift.

###### Whole-draft and branch views

Review scope shifts from whole-file passes to multi-level zoom as drafts grow long or branches grow dense. On short and medium drafts, Passes 1 through 3 inspect the full stripped text, headings-only view, live point tree, and prose draft in one shot. On long drafts, a full tree exceeds working memory and single-pass reviewers suffer middle-section attention fatigue. **Multi-level zoom** scales all three passes while keeping Pass 1 blind and order checks global. Zoomed-in branch views also let reviewers inspect dense or recently rewritten sections closely. Multi-level zoom coordinates four steps:

- **Zoomed-out macro-level (top-level) checks:** Helper scripts collapse the live point tree to two levels below the root. Pass 2 audits top-level flow and grouping with leaf bullets hidden.
- **Zoomed-in Pass 1 (strictly blind):** Helper scripts slice branches in document order and stamp each branch's heading-stripped prose with full-draft (global) block numbers. Each slice also receives the Assumed line plus a flat glossary of earlier terms and baseline definitions built deterministically from prior branches' Sheet 1 records, with zero headings or tree nodes.
- **Zoomed-in Passes 2 and 3 (scoped context):** Passes 2 and 3 receive the branch's prose, headings, point-tree slice, and parent chain to the root. Pass 2 also receives Sheet 1's rebuilt outline. On dense or tangled branches, helper scripts export a temporary single-round branch outline for focused review and Step 4 edits. Scripts then splice the edited slice back into the main live point tree and delete the temporary file before the next Step 3 audit.
- **Global Sheet 1 merge:** Helper scripts merge all per-branch Sheet 1 records so prerequisite and term order checks still run globally across the full draft.

##### Deterministic helper scripts

Deterministic helper scripts prepare those stripped, headings-only, and zoomed review views. For verification, they enforce only rules passing two strict tests. Every flagged case must be a real mistake with no valid exceptions, and code must verify the relevant structured sheet field 100% reliably. Four bookkeeping checks pass that bar across Sheets 1 through 3:

- **Exact live-file hash match:** Sheets 1 through 3 must match the prose draft's SHA-256 hash, and Sheet 2 must match the main live point-tree hash. Scripts reject any mismatched sheet as stale.
- **Strict prerequisite and term order:** Using Sheet 1 global block numbers, scripts verify that every logged prerequisite precedes its dependent block and every logged non-trivial term (outside the Assumed line) is explained at or before first use.
- **Explicit concept-list coverage:** When the human supplies an explicit concept list, the review sheets must mark every item explained, with no missing or guessed items.
- **Zero open defects:** Sheets 1 through 3 must list zero open structural, clarity, tone, or accuracy defects.

Helper scripts exclude brittle surface rules (word counts, line caps, regexes) because those rules falsely reject valid tables, quoted bad drafts, and parallel sections. Leaving prose-quality judgment to agent reviewers keeps helper scripts trustworthy.

##### Defect pooling and priority selection

Step 3 pools hash-matched sheet findings, bookkeeping failures, and human feedback, then picks at most three top-impact problems to fix next. On any stale hash, Step 3 reruns the affected pass (followed by Pass 2 whenever Pass 1 reruns) and rechecks refreshed sheets until all hashes match before merging all remaining failures into one defect pool.

The human can watch both live files at any time and add confidence-weighted items to that pool. High-confidence issues take top priority. Rough feelings ("something feels off here") carry lower weight yet stay in the pool so later rounds can explore cleaner options once top defects clear.

From that pool, Step 3 selects at most the **three highest-impact problems** to prevent scattered band-aid patches on a broken outline. **Blast radius** measures impact: how badly an unfixed defect breaks reader understanding, or how much downstream prose a fix must rewrite. Higher-level Pyramid breaks usually outrank leaf flaws because reorganizing a parent rewrites its child leaves and downstream flow. Lower-level flaws jump ahead only when their blast radius crosses leaf boundaries: a false core fact disproving an upper point, a reused undefined term, or an unfocused paragraph blocking parent review. Once upper defects clear, Step 3 selects isolated leaf flaws directly.

#### Step 4: Scale-matched defect repair

Step 4 fixes each selected problem at its exact scale, from the whole outline down to one paragraph or sentence. It matches each defect to a repair tactic (local edits or parallel rebuilds) and sequence (outline-first for major breaks or direct leaf rewrites).

##### Repair tactics

Local tree edits patch clear node or ordering bugs under passing parents, while escalated structural breaks trigger tightly scoped parallel rebuilds.

###### Local tree edits

When Sheet 1 or Sheet 2 flags a node or ordering bug under a passing parent, apply **directed tree-edit operators** (single-shot edits to one node or sibling order). Update both the live point tree and matching prose to **split** packed nodes, **merge** duplicates, **reorder** broken chains, or **promote or demote** misplaced nodes.

###### Parallel rebuilds

**Diverge-and-converge** generates competing candidates in parallel and picks the simplest valid winner, escaping the first-framing trap of patching one draft in place. Escalate to it whenever Pass 2 flags a generic bucket parent, a vague flat dump of locally true facts, unanchored patchwork, broken MECE or item placement, or two or more structural defects under one parent. Failed local edits escalate the same way. Scope each rebuild to that failing parent's sub-tree so passing sibling branches stay intact.

Scaled to problem difficulty, diverge-and-converge combines two parallel drafting tracks with critique and subtractive selection:

- **Top-down anchor-first drafting:** Parallel drafters start in fresh chats with distinct vantage points (such as spatial component ownership, a baseline state or operation timeline, or constraint-driven derivation). Each starts from the section's core question and one small concrete anchor, blind to the old draft and any extracted fact list while reading source code or specifications directly so anchors reflect real system parts. Drafters stay free to cut off-scope trivia or demote minor details.
- **De-ordered bottom-up re-clustering:** Parallel drafters rebuild clusters from verified code facts after stripping prior grouping and sequence from the old draft. Repo-aware drafters add code-valid candidates grounded in real execution order.
- **Multi-angle critique:** Reviewers compare candidates on bounded-sketch spillover and concept ping-pong (while allowing minor subordinate caveats), code accuracy, execution dependencies, and complexity-matched depth. Critics avoid treating incidental facts from an earlier messy draft as a mandatory 100% coverage quota.
- **Shorter-tie convergence and subtraction:** The shorter-tie rule and Technical Check 2 compression filter candidates by subtraction. They keep a new classification only when it simplifies child points, subtracting invented taxonomy labels whenever plain anchored points are simpler.

##### Repair sequence by defect scale

Repair sequence matches defect scale, settling major outlines across rounds before prose rewrites while repairing isolated leaves directly.

On major outline breaks spanning the whole tree or a large branch, agents iterate on short outline bullets across multiple outline-only check-and-edit rounds. Those rounds keep refining past the first merely defensible MECE split using tree-only checks (filtered Pyramid logic, bounded-sketch anchors, item placement, and tree-level code dependencies). They skip Pass 1 and prose-fidelity checks while existing prose stays untouched on disk as reference material. Once macro-level tree defects clear, writers rewrite each affected prose branch as a whole, conveying the tree's logic while targeting all structural and technical checks before returning to full Step 3. On hard branches, writers draft competing prose versions before converging.

On isolated leaf flaws under a sound tree (a murky paragraph, stacked-caveat sentence, dense numeric trace, or awkward definition), Step 4 leaves the tree untouched. It runs diverge-and-converge directly on leaf rewrites or local compression of verified passages. If concrete numbers or edge cases expose a missing prerequisite or bad upper split, Step 4 escalates upward, updating the affected tree nodes before settling their paragraphs.

#### Step 5: Iterative looping and quality guards

Step 5 loops both live files back through Steps 3 and 4. It requires section-scoped passes on long drafts before stopping, enforces a rough minimum time target, and runs periodic loop audits.

##### Section-scoped passes on long drafts

Once macro-level outline defects clear on a long draft, Step 5 requires **parallel section-scoped `Step 3 -> Step 4 -> Step 3` passes** followed by a full-draft merge check before stopping. Macro-level outline rounds can leave local paragraph walls, stuffed headings, or multi-clause sentences inside individual sections.

Each parallel worker edits an isolated section slice (hashing that slice during its pass) to audit and repair its local sub-tree, paragraph grouping, headings, and sentences. Workers reuse the main loop's Step 1 and Step 2 checks and keep read-only full-draft context restricted to Step 4 writers and Passes 2 and 3, while their Pass 1 stays blind via the prior-branch flat glossary. Section passes stop short of full five-step recursion: skipping duplicate Step 1 recall, separate persistent live-file pairs, and nested Step 5 time targets avoids extra agent overhead and cross-section term drift. Whenever a local fix exposes a flaw crossing section boundaries, the worker escalates that item back to the main live point tree.

Once parallel section slices splice back into the main live files, Step 5 runs a full-draft Step 3 check to verify global term order, cross-section transitions, and zero open defects. That merge check runs multi-level zoom plus a full-draft headings-only view.

##### Minimum time target and stop rules

Using a **time budget as a rough minimum effort target** sets a floor against shallow single-pass exits, with no hard cutoff forcing a broken draft to ship:

- **Early clear:** Before target time, advance long drafts into section-scoped passes once macro checks clear. Otherwise, on clean passes, skip Step 4 and run fresh blank-session Step 3 probes for missed flaws, off-scope details, or compressible repetition.
- **Clean stop:** Past target time, stop once open problems clear, required long-draft section passes and their full-draft merge check finish, and all four bookkeeping checks pass. Stopping here prevents endless nitpicking.
- **Stall escalation:** If rounds stall or oscillate between competing fixes at any point, escalate to the human to pin the winning choice for later rounds.

##### Periodic loop audits

Periodic loop audits keep checks accurate over long runs and catch slow cross-round regressions.

**Check and script upkeep:** Every few rounds, Step 5 refreshes the recalled Pyramid checklist and its subtractive pitch filter so consulting-pitch habits creeping back over long runs get stripped again. It also audits helper scripts for bugs such as a broken term-order check. Step 5 patches checklist gaps on misses and fixes confirmed script bugs right away, since missed flaws reach cold readers and buggy scripts block valid work. Isolated agent false alarms usually cost a minor rephrase, while weakening a rule after one complaint creates blind spots, so Step 5 holds checklist rules steady unless repeated false alarms cause cross-round churn.

**Blind milestone comparisons:** Periodically, a blank-session agent compares the current live files against a saved milestone pair at the same target depth and concept scope. Step 5 labels them `Version A` and `Version B` without timestamps or round numbers, exposing creeping repetition or off-scope bloat free of recency bias. On cold-reader clarity and coverage ties, the reviewer applies the shorter-tie rule. Step 5 routes regressions into Step 3's defect pool without auto-reverting, so Pass 3 and Step 4 preserve verified code-accuracy fixes while trimming bloat or restoring simpler structure.
