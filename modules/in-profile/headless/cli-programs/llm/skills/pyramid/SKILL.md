---
name: pyramid
description: >
  Multi-agent Pyramid verification and rebuilding loop for complex technical explanations and articles, pairing a live prose draft with a compact live point tree. Manual invocation only: load only when the user explicitly asks for `pyramid` or `/pyramid`.
disable-model-invocation: true
# Design conversation (agy): e6692bff-a6b0-4c93-9731-2b745ada1c07
---

# Pyramid: Problems and Methods for Explaining Complex Technical Work

When invoked on a technical topic, question, or existing draft, run the five-step multi-agent loop below:

1. **Announce both live files first:** Pick or confirm paths for the **prose draft** and the **live point tree** (creating a scratch directory for intermediate review sheets and helper scripts), and report both live paths immediately so the human can watch updates and send feedback at any time.
2. **Confirm open parameters briefly:** Use the user's stated minimum time target and target detail depth; if unspecified, state a sensible default minimum time target (or ask when ambiguous) and let human feedback steer overall depth.
3. **Use real multi-agent separation:** Run blank-session and repo-aware passes in separate subagents or external agent sessions (do not simulate blank-session checks inside writer context), and write or refresh small deterministic helper scripts in scratch for heading-stripping, multi-level zoom, and the four sheet bookkeeping checks.
4. **Depth is clarity, never bloat:** Keep nodes simple, apply the shorter-tie rule on equal coverage and depth, and reserve length strictly for load-bearing structure and concrete proofs on tricky logic.

---

Assumed: coding agents (AI software assistants), Markdown, regular expressions (regex), and SHA-256 hashes.

One-pass explanations from a coding agent's session memory break down on subtle logic and hide flaws that stall cold readers (fresh readers with no shared session context). For explanations of complex code, bugs, algorithms, or designs where misunderstanding is costly, a five-step multi-agent loop verifies and rebuilds drafts outside writer session memory.

## 0. Clear structure and trustworthy leaves

Clear, trustworthy technical writing pairs two halves: a sound point tree organizing ideas across scales, and verified leaf paragraphs carrying accurate, self-contained detail. A **point tree** is the hierarchy of single-idea points beneath linear prose, and **leaf paragraphs** are its bottom-level paragraphs.

### Sound point trees organize single-idea nodes

Beneath linear prose, every upper node in a point tree states one clear point, concept role, or step short enough to hold in working memory. Each leaf paragraph makes one short point in direct sentences with a clear subject, action, and result, omitting details that add nothing. A paragraph or section (a block) too vague or packed to state as one simple point holds no defined idea, leaving readers unable to judge its links to neighboring points.

Inside a sound point tree, every parent summarizes and governs its children while sibling points follow one logical order. Siblings under one parent also share one clear relationship:

- **Breakdown:** The parent names one whole, and its children divide that whole along one axis with no overlap or gaps.
- **Step-by-step chain:** Each point picks up the previous concept or state and advances it one step (`A -> B`, `B -> C`).
- **Contrast:** The parent states a difference or trade-off, and the child points compare options across the same criteria.

Concrete examples and scope limits sit subordinate to the single point they illustrate or bound, outside sibling lists. Removing an example leaves that main point standing, confirming it is subordinate.

### Verified leaf paragraphs stay clear, depth-matched, and code-accurate

A sound point tree still fails cold readers if its leaf paragraphs leak unstated assumptions or skim hard logic. Every leaf paragraph must define non-trivial terms and derive non-obvious numbers without relying on private writer memory. Each leaf must also match its detail depth to the difficulty of the underlying logic and reflect how the real code behaves.

## 1. Why one-pass workflows fail

One-pass workflows from active session memory break point-tree structure, corrupt technical leaves, and slip past naive post-writing checks.

### One-pass drafting corrupts structure and technical leaves

#### Flat drafting breaks Pyramid structure

Because finished prose is linear, one-pass drafting stays flat, skips hierarchical thinking, and breaks Barbara Minto's four Pyramid Principle rules across words, sentences, paragraphs, and sections:

- **Conclusion first fails:** Agents dump unfocused blocks or answer high-level questions with walls of low-level code before explaining main ideas. Even accurate words can fail to form one clear sentence point.
- **Vertical summary fails:** Locally true blocks sit under generic bucket headings like "Overview", "Architecture", or "Details" that summarize nothing. At every scale, valid pieces fail to add up to the level above.
- **Same-kind grouping fails:** Sibling lists break MECE (Mutually Exclusive and Collectively Exhaustive) grouping by mixing categories, overlapping items, or silently omitting required cases.
- **Logical order fails:** Points spill out in memory-recall order with sudden jumps and dropped chain links.

One-pass drafting also appends new text without revising broken outlines, even when deeper details contradict earlier sections.

#### Technical leaves leak session memory, flip depth, or drift from code

Even under a valid outline, one-pass leaf prose leaks the symbols, constants, and recent edits loaded into active session memory during coding, assuming cold readers share that private context:

- Code symbols, acronyms, and variables appear with no introduction.
- Ordinary words carry hidden technical meanings without warning, such as "lookahead" meaning a fixed count of upcoming items checked before a choice.
- Two distinct concepts share one word, or one value switches names halfway through.
- Unexplained magic numbers appear with no math showing where those values came from.
- Sentences recite recent code edits before explaining how the current system works.

One-pass leaf prose also flips detail depth upside down. Complex systems mix simple glue code (connecting code that only passes data between steps) with subtle, bug-prone rules. Casual drafting pads that glue code with filler or lists of what it does not do while waving past tricky logic in one vague summary line.

One-pass drafting from stale memory or uninspected assumptions also produces smooth prose that omits edge cases or misstates how the real code behaves.

### Drafting intuition and naive post-writing checks miss those flaws

Fluent next-word drafting creates no friction to warn the writer. Three common post-writing checks miss the same gaps because they share writer context or inspect only surface text:

- **Self-review:** The writer still holds missing facts in session memory and silently fills the exact gaps that stall cold readers.
- **Careless second agents:** A reviewer sharing writer chat history misses flaws, excuses early gaps using later text, and waves generic bucket headings past easy yes/no prompts.
- **Surface text scripts:** Markdown regex and word-count scripts inspect surface shapes (line length, punctuation) blind to meaning, missing logic gaps while pushing writers to distort plain prose.

## 2. Method: paired live files and a five-step loop

Two paired live files updated in place every round and five ordered steps fix structural and technical flaws outside writer session memory.

### Paired live files expose live updates and separate structure from prose

At startup, the loop announces the paths of both live files (the prose draft and the live point tree) so the human can watch live updates at any time. Before the first audit, the loop either seeds both from an existing draft by extracting its initial point tree, or builds both from verified code facts.

The two live files separate structural checking from readable prose. The live point tree strips body prose to a compact, mind-map-style outline of short points, concept roles, or steps (about 6 to 15 words each) for fast flow checks, cheap outline comparisons, and blind prose-to-tree audits. The prose draft keeps short, natural headings and conveys the tree's logic without matching it word for word, while review passes still audit individual paragraphs and sentences.

### Five ordered steps audit, rebuild, and maintain both files

Across those two live files, Steps 1 and 2 establish structural and technical checks, Step 3 audits every scale to pick at most three high-impact problems, Step 4 repairs them at their exact scale, and Step 5 iterates with minimum-time and check-maintenance guards.

#### Step 1: Blank-session Pyramid recall

Step 1 starts a blank-session agent (a fresh agent with no prior chat or repository history) to recall Barbara Minto's _The Pyramid Principle_ from training data, recovering structural tests and edge-case red flags free of writer-context bias. Recall turns Minto's four rules into operational checks:

- **Governing point and simplicity:** Compress or split any block lacking one clear, checkable point (such as a topic label, empty umbrella phrase, or unfocused statement) before reviewers judge its links.
- **Vertical summary alignment:** Read upward, child points add up directly to the parent. Read downward, they answer its natural "Why?" or "How?" question at the right detail level (high-level ideas before full code).
- **Same-kind MECE grouping and item placement:** Test sibling categories by asking where each required concept fits. Any item fitting nowhere, or barely fitting, exposes a flawed split.
- **Logical ordering:** Verify siblings follow a deductive chain (premise to conclusion) or an inductive sequence (time or cause order, structural parts order, or ranked importance).

#### Step 2: Extensible technical checks

Step 2 adds an extensible suite of domain-specific technical checks to Minto's structural rules, starting with three core checks covering cold-reader clarity, matched depth, and code accuracy.

##### Technical Check 1: Cold-reader terms, numbers, and baseline

Technical Check 1 keeps every term, number, name, and system baseline self-contained for cold readers without stuffing prose with parentheticals:

- **Prerequisites:** Put genuine prerequisites in one short, optional Assumed header line at the top with no padding.
- **Plain roles first:** Drop incidental code symbols unnecessary for later points and state their roles in plain words so they do not trigger cascading inline definitions.
- **Term definitions:** Explain every remaining symbol, acronym, variable, or ordinary word with a hidden technical meaning at or before first use, grouping batches of parallel terms into compact bullets or a table.
- **Numbers, names, and baseline:** Derive non-obvious numbers from formulas at or before first use, keep one consistent name per value, and explain how the current system works before proposed changes.

##### Technical Check 2: Matched depth and derivation

Technical Check 2 governs how much low-level detail enters each block while leaving overall document depth open to the reader's task.

###### Consistent zoom and causal focus

Inside each block, writers match detail depth to complexity and hold one consistent zoom level. They put core ideas before full code, trim filler and irrelevant negatives around simple glue code, and move deeper mechanics into subordinate blocks so one sentence never mixes high-level architecture with low-level byte details. They also keep causal explanation focused on how and why mechanisms work, placing exhaustive field or flag catalogs into compact tables or dropping unneeded trivia.

###### Concrete numeric walkthroughs for tricky logic

Tricky, bug-prone logic requires a concrete numeric walkthrough from a naive baseline through a breaking case to the minimal fix, backed by short aids (plain analogies, short pseudocode, timestamp traces, or simple pipeline sketches) whenever prose gets dense.

**Worked example: `acquire(now)` storage rate limiter.** This function paces storage reads on a bandwidth-limited link against two hidden timing hazards: jitter (unpredictable wake-up delay) and idle bursts (backlogged read floods after a quiet pause). Concrete numbers expose both bugs:

- `now`: the current timestamp in nanoseconds (`ns`).
- `128 KiB`: the size of each read (`1 KiB = 1,024` bytes, so `128 * 1,024 = 131,072` bytes).
- `40.96 GB/s`: the link bandwidth (`1 GB = 10^9` bytes and `1 s = 10^9 ns`, so the `10^9` factors cancel to `40.96` bytes per nanosecond).
- `slot_ns`: the required spacing between read starts (`131,072 / 40.96 = 3,200 ns`).
- `next_slot`: the scheduled start timestamp for the next allowed read. `acquire(now)` sleeps until `next_slot` whenever `now < next_slot` and starts a read right away whenever `now >= next_slot`.

A typical one-pass summary hides both hazards behind unexplained jargon and magic numbers. It reads: "`acquire()` uses a lookahead `next_slot` of `3,200 ns` with clamping so reads stay smooth under jitter and idle periods." That line leaves `3,200 ns` underived, treats "lookahead" as obvious, omits throughput loss from late wake-ups, and buries the idle burst inside "with clamping".

Resetting `next_slot` from wake-up time locks in every jitter delay and loses about `18%` throughput at `700 ns` jitter. A read starts at `10,000 ns` and sets `next_slot = 13,200 ns`. A naive rule resets `next_slot` from wake-up time (`next_slot = now + slot_ns`). Waking `700 ns` late at `now = 13,900 ns` stretches the read gap to `13,900 - 10,000 = 3,900 ns`. Resetting `next_slot` to `13,900 + 3,200 = 17,100 ns` locks in that `700 ns` slip so the next read cannot recover it. When wake-ups repeatedly run `700 ns` late, the link wastes `700 ns` out of every `3,900 ns`, losing about `18%` (`700 / 3,900`) of throughput.

Advancing from the schedule (`next_slot = next_slot + slot_ns`) recovers the full `700 ns` jitter delay. On the late wake-up at `13,900 ns`, that rule sets `next_slot = 13,200 + 3,200 = 16,400 ns`. That shrinks the next read gap to `16,400 - 13,900 = 2,500 ns`, keeping average link rate on target.

That same schedule-advance rule breaks after a quiet pause by unleashing a `301`-read flood. Starting from `next_slot = 13,200 ns`, suppose the caller pauses `960,000 ns` and returns at `now = 973,200 ns`. Because reads start right away while `now >= next_slot`, `960,000 / 3,200 = 300` catch-up calls run back-to-back until `next_slot` reaches `973,200 ns`. One more call at `973,200 ns` starts right away and pushes `next_slot` to `976,400 ns`, unleashing `301` reads in an instant flood.

Clamping how far `next_slot` can lag behind `now` with `burst_cap = 3,200 ns` (one slot) fixes both breaking cases. Re-reading the nanosecond clock (`read_clock()`) after sleep keeps `now` current so clamping still caps the burst if a sleep stalls longer than one slot:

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

###### Local compression and the shorter-tie rule

Verifying low-level code stays separate from dumping every verified detail into final prose. Once verbose low-level passages (simple glue code, boilerplate narration, or exhaustive field trivia) check out against real code, writers can compress that branch locally into several clear points plus plain causal sentences, then re-verify cold-reader clarity and code accuracy. Compression must preserve concrete numeric proofs wherever naive logic fails on subtle timing, boundary, concurrency, or math rules.

**The shorter-tie rule:** Whenever two versions preserve the same agreed target depth, verified facts, edge cases, and required walkthroughs, keep the shorter, easier-to-read version.

###### Open, human-steered overall depth

Across a whole document, choosing overall target detail depth remains an open, task- and reader-specific decision. Because no fixed check or reviewer holds a universal detail ceiling, human feedback steers overall depth whenever the prompt leaves it open.

##### Technical Check 3: Code accuracy and completeness

Technical Check 3 verifies every formula, boundary condition, and behavioral claim directly against the real codebase and specifications, plus every item on any optional human-provided explicit concept list.

#### Step 3: Multi-agent checks and top-three selection

Step 3 turns the Pyramid and technical criteria into a ranked list of at most three problems to fix next. It runs three multi-agent review passes, verifies four bookkeeping rules with deterministic helper scripts (scripts that always produce the same output for the same input), and pools verified findings to select the highest-impact fixes.

##### Three review passes and multi-level zoom

Three review passes audit every scale by pairing blank-session agents with repo-aware agents (agents carrying repository files, code, and prior-round history). Blank-session agents read cold and trip on every unspoken leap, while repo-aware agents catch subtle code rules and real edge cases. Each pass logs findings on its own **structured review sheet** (a fixed-field log recording hashes, defects, and block numbers) tagged with current file SHA-256 hashes, running across the whole file on short drafts or through zoomed views on long drafts.

###### Role-split passes across Sheets 1 through 3

**Pass 1 (blind bottom-up -> Sheet 1):** Helper scripts withhold the live point tree, strip titles and Markdown headings while keeping any Assumed line, and stamp the input with the prose draft's SHA-256 hash. Reading only that heading-free text, a blank-session agent checks individual paragraphs and sentences before rebuilding each block's one-line point, a step called **reverse outlining**.

Pass 1 never guesses writer intent; it flags vague sentences, stray filler, parenthetical-stuffed paragraphs, overpacked blocks, and blocks lacking one concrete point. It then groups valid points upward on Sheet 1 while logging prerequisites, comprehension gaps, and each term's first-use and explanation block numbers.

**Pass 2 (revealed-parent Pyramid -> Sheet 2):** A second blank-session agent compares Sheet 1's unaltered rebuilt outline and the draft's Markdown headings against the live point tree. It flags dropped or contradicted points, generic bucket headings, and multi-branch sections flattened into long ungrouped paragraph walls.

Pass 2 checks vertical alignment in both directions: reading upward exposes bare parts lists like "Parser", "Scheduler", and "Storage" that jump across unrelated details, while reading downward exposes single-path walkthroughs that omit error handling or concurrency. It also applies Minto's recalled checklist (including catching skipped steps) and runs a **deletion test** asking what breaks in the parent if a paragraph is removed. Pass 2 logs all findings on Sheet 2 stamped with both live-file hashes.

**Pass 3 (code-skeptic -> Sheet 3):** A repo-aware agent with codebase and specification access audits code accuracy, subtle code rules, full concept coverage, any custom domain checks, and complexity-matched local depth without assuming a universal detail ceiling. It logs all findings on Sheet 3.

###### Full-draft views and multi-level zoom

On short and medium drafts, Passes 1 through 3 inspect the full stripped text, live point tree, and prose draft in one shot. On long drafts where a full tree exceeds working memory and a single pass suffers middle-section attention fatigue, **multi-level zoom** scales those three passes without losing Pass 1 blindness or global order checks:

- **Zoomed-out macro checks:** Helper scripts collapse the live point tree to its top two levels below the root so Pass 2 reviewers audit macro flow and top-level grouping with leaf bullets hidden.
- **Zoomed-in Pass 1 (strictly blind):** Helper scripts slice one branch at a time, giving Pass 1 only the Assumed line, a flat glossary of terms defined in earlier branches (with zero headings or tree nodes), and the branch's heading-stripped prose stamped with full-draft global block numbers.
- **Zoomed-in Passes 2 and 3 (scoped context and cleanup):** Passes 2 and 3 receive the branch's full prose, Markdown headings, and live point-tree slice (plus Sheet 1's rebuilt outline for Pass 2), along with its parent chain up to the root and, for dense or tangled branches, a temporary branch outline file. Each temporary branch outline is a single-round working view: Step 4 splices accepted edits back into the canonical live point tree and deletes the temporary file before Step 3 re-audits.
- **Global Sheet 1 merge:** Helper scripts merge all per-branch Sheet 1 records so prerequisite and term order checks still run globally across the full draft.

##### Four deterministic bookkeeping checks

Beyond preparing heading-stripped Pass 1 input and multi-level zoom views, deterministic helper scripts enforce only rules passing two strict tests: every flagged case must always be a real mistake with no valid exceptions, and code must verify the relevant structured sheet field 100% reliably. Four bookkeeping checks pass that bar across Sheets 1 through 3:

- **Exact live-file hash match:** Sheets 1 through 3 must match the prose draft's SHA-256 hash, and Sheet 2 must match the canonical live point-tree hash. Scripts reject any mismatched sheet as stale.
- **Strict prerequisite and term order:** Using Sheet 1 global block numbers, scripts verify across the full draft that prerequisites precede dependent blocks and every non-trivial term (outside the Assumed line) is explained at or before first use.
- **Explicit concept-list coverage:** When the human gives an explicit concept list, the review sheets must mark every item clearly explained, with no missing or guessed items.
- **Zero open defects:** Sheets 1 through 3 must list zero open defects, including parenthetical-stuffed paragraphs, flattened paragraph walls, prose-to-tree mismatches, and factual errors.

Helper scripts exclude brittle surface rules (word counts, line caps, regexes) because those rules falsely reject valid tables, quoted bad drafts, and parallel sections. Leaving prose-quality judgment to agent reviewers keeps helper scripts trustworthy.

##### Defect pooling and blast-radius selection

On any stale hash, Step 3 reruns the affected pass (followed by Pass 2 whenever Pass 1 reruns) and rechecks refreshed sheets until all hashes match. It then merges all remaining sheet and bookkeeping failures into one defect pool.

The human can watch both live files at any time and add confidence-weighted items to that pool. High-confidence issues take top priority. Rough feelings ("something feels off here") carry lower weight yet stay in the pool so later rounds can explore cleaner options once top defects clear.

From that pool, Step 3 selects at most the **three highest-impact problems** to prevent scattered band-aid patches on a broken outline. **Blast radius** measures impact: how badly an unfixed defect breaks reader understanding, or how much downstream prose a fix must rewrite. Higher-level Pyramid breaks usually outrank leaf flaws because reorganizing a parent rewrites the leaves beneath it and reshapes the whole story. Lower-level flaws jump ahead only when their blast radius spreads beyond one leaf: a false core fact disproving an upper point, an undefined term reused across blocks, or an unfocused paragraph stopping parent review. Once upper defects clear, isolated leaf flaws are selected directly.

#### Step 4: Directed tree edits and diverge-and-converge across scales

Step 4 fixes each selected problem at its exact scale, from the whole outline down to one paragraph or sentence. For simple local bugs under a sound parent, it applies **directed tree-edit operators**, single-shot local edits to one outline node or sibling order. For harder splits, it runs **diverge-and-converge** rebuilding, generating competing candidates in parallel and selecting the simplest valid winner to escape the first-framing trap of patching one draft in place.

##### Directed tree edits and purposeful divergence

Step 4 matches the repair tactic to the structural failure:

- **Directed tree-edit operators:** When Sheet 1 or Sheet 2 flags a clear local node or ordering bug under a parent whose grouping already passes Pass 2, apply one direct edit to the live point tree and its matching prose block: **split** packed nodes, **merge** duplicates, **reorder** broken chains, or **promote or demote** misplaced nodes.
- **Escalation to re-axis or bottom-up re-clustering:** Step 4 escalates whenever Pass 2 flags a generic bucket parent, broken MECE or item placement, two or more structural defects under one parent, or a prior local edit that failed. Agents either **re-axis** (slice siblings along a fresh dimension) or run **bottom-up re-clustering** (regroup verified code facts from scratch into new categories), scoped strictly to that failing parent's sub-tree so passing sibling branches stay intact.

During diverge-and-converge, Step 4 dispatches parallel agents to explore distinct slicing axes (such as layer, lifecycle phase, or data path) or scoped bottom-up clusters, scaling agent count up on harder problems. Blank-session agents draft from verified code facts and the selected problems without seeing the old draft, while repo-aware agents draft code-valid candidates. Reviewers compare candidates side by side against structural and technical checks, with repo-aware reviewers rejecting any candidate that breaks real execution order or code dependencies, then pick or blend the simplest valid winner using the shorter-tie rule on equal candidates.

##### Scale-matched entry from outline to leaves

For outline breaks across the whole tree or a branch sub-tree, Step 4 runs diverge-and-converge top-down on short outline bullets first, updating the live point tree before spending effort on prose. Agents then rewrite each affected prose branch as a whole to convey the updated tree's logic, drafting competing prose versions on hard branches.

When a branch spans interlocking parts like protocol phases, memory layouts, or scheduling rules, separate blank-session agents draft each part from verified facts using one shared term table that assigns where each term is defined. A repo-aware agent then verifies that the combined prose preserves every subtle detail.

When the live point tree holds and a defect sits inside an isolated leaf (a murky paragraph, dense numeric trace, or awkward definition), Step 4 leaves the tree untouched. It runs diverge-and-converge directly on competing leaf rewrites, including locally compressing verified low-level walls. If concrete numbers or edge cases still expose a missing prerequisite or bad upper split, agents move up to update the affected live point-tree nodes first, then settle the paragraphs beneath them.

#### Step 5: Minimum-time looping and periodic maintenance

Step 5 loops both live files back through Steps 3 and 4 under a minimum time target while running periodic maintenance to keep checks sharp and catch cross-round drift.

##### Minimum time target and stop rules

Using a **time budget as a rough minimum effort target** sets a floor against shallow single-pass exits, with no hard cutoff forcing a broken draft to ship:

- **Early clear:** Skip Step 4 and run fresh blank-session Step 3 checks to probe for missed flaws, off-scope low-level details, or repetition to compress.
- **Clean stop:** Once target time elapses, continue until all open problems clear and all four bookkeeping checks pass, then stop to prevent endless nitpicking.
- **Stall escalation:** If rounds stall or oscillate between competing fixes, escalate to the human to pin the winning choice for later rounds.

##### Periodic check maintenance and blind milestone comparisons

**Periodic check maintenance:** Every few rounds, Step 5 refreshes recalled checklists and audits helper scripts for bugs (such as a broken term-order check). Missed flaws let broken prose reach cold readers, and buggy scripts falsely block valid work, so Step 5 fixes both right away. Isolated agent false alarms on valid prose cost only a minor clarity rephrase, while softening a checklist rule after one complaint creates blind spots. Step 5 therefore holds checklist rules steady after isolated false alarms, relaxing a rule only when repeated false alarms cause cross-round churn.

**Blind milestone comparisons:** Periodically, a blank-session agent compares the current live files against an earlier milestone, with the two pairs anonymized as `Version A` and `Version B` under the same agreed target depth and required concept scope. Hiding which draft is newer exposes creeping repetition or off-scope bloat with zero recency bias, and the reviewer applies the shorter-tie rule when both versions tie in clarity and accuracy. Step 5 routes any detected regression into Step 3's defect pool without auto-reverting, preserving earlier accuracy fixes while Step 4 restores the simpler structure.
