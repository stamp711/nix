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
3. **Use real multi-agent separation and staged zoom:** Run blank-session and repo-aware passes in separate subagents or external agent sessions (including Step 1's recall-and-pitch-filter pair, outline-only rounds before prose on major restructures, and parallel section-scoped `Step 3 -> Step 4 -> Step 3` passes before clean stop on long drafts), and write or refresh small deterministic helper scripts in scratch for heading-stripping, headings-only views, multi-level zoom, and the four sheet bookkeeping checks.
4. **Clarity and honest tone without bloat:** Keep nodes, headings, and sentences to one clear idea, state only earned causality and exact factual boundaries without pitch rhetoric, apply the shorter-tie rule on equal coverage and depth, and reserve length for load-bearing structure and concrete proofs on tricky logic.

---

Assumed: coding agents (AI software assistants), Markdown, regular expressions (regex), and SHA-256 hashes.

One-pass explanations from a coding agent's session memory break down on subtle logic and hide flaws that stall cold readers (fresh readers with no shared session context). For explanations of complex code, bugs, algorithms, or designs where misunderstanding is costly, a five-step multi-agent loop verifies and rebuilds drafts outside writer session memory.

## 0. Clear, trustworthy technical writing

Clear, trustworthy technical writing pairs two halves: a sound point tree and verified leaf paragraphs. A **point tree** is the hierarchy of single-idea points that organizes ideas beneath linear prose. **Leaf paragraphs** are its bottom-level paragraphs, carrying accurate, self-contained detail.

### Sound point trees

Every upper node in a point tree states one clear point, concept, or step short enough to hold in working memory. Headings, leaf paragraphs, and sentences follow the same single-idea rule at their own scale. Each heading names one concept already clear at that section's level, free of multi-item lists or lower-level details. Each leaf paragraph makes one short point in direct sentences. Every sentence carries one main step. Caveats move into separate follow-up sentences, and unneeded details stay out.

A paragraph or section (a block) too vague or packed to state as one simple point holds no defined idea. Without one defined idea, readers cannot judge how that block links to neighboring points.

Every parent summarizes and governs its children, and sibling points follow one logical order. Siblings under one parent share one clear relationship:

- **Breakdown:** The parent names one whole, and its children divide that whole along one axis with no overlap or gaps.
- **Step-by-step chain:** Each point picks up the previous concept or state and advances it one step (`A -> B`, `B -> C`).
- **Contrast:** The parent states a difference or trade-off, and the child points compare options across the same criteria.

Concrete examples and scope limits sit subordinate to the single point they illustrate or bound, outside its sibling list. Removing an example leaves that main point standing, confirming it is subordinate.

### Trustworthy leaf paragraphs

A sound point tree still fails cold readers if its leaf paragraphs leak unstated assumptions, distort depth, drift from code, or posture for authority. Every leaf paragraph defines non-trivial terms and derives non-obvious numbers without relying on private writer memory. Detail matches logic difficulty, keeping routine code brief while giving subtle rules full explanation. Claims reflect how the real code and its boundary conditions behave. Prose keeps a matter-of-fact tone stating only supported causes and factual boundaries, free of hype or stacked counts of unintroduced categories.

## 1. Why one-pass workflows fail

One-pass workflows from active session memory break point-tree structure, corrupt technical leaves, and slip past naive post-writing checks.

### One-pass drafting failures

A draft can hold accurate paragraphs under a broken outline, or a valid outline undermined by leaky leaf prose. One-pass drafting typically breaks at both levels.

#### Point-tree structure failures

Drafting linear prose without a point tree breaks Barbara Minto's Pyramid Principle (a top-down method for structuring prose as a point tree) across every scale, violating all four rules:

- **Conclusion first fails:** Agents dump unfocused blocks or answer high-level questions with walls of low-level code before explaining main ideas.
- **Vertical summary and unit clarity fail:** Locally true blocks sit under generic bucket headings like "Overview", "Architecture", or "Details" that summarize nothing. Even accurate words can fail to form one clear sentence point, and headings or sentences get stuffed with multi-item lists, lower-level mechanics, or stacked caveats.
- **Same-kind grouping fails:** Sibling lists break MECE (Mutually Exclusive and Collectively Exhaustive) grouping by mixing categories, overlapping items, or silently omitting required cases.
- **Logical order fails:** Points spill out in memory-recall order with sudden jumps and dropped chain links.

Appending new text then leaves stale outlines frozen, even when deeper details contradict earlier sections.

#### Technical leaf failures

Even under a valid outline, one-pass leaf prose breaks across four technical dimensions: session-memory leaks, inverted depth, code drift, and fake-authoritative tone.

First, one-pass leaf prose leaks private context from active session memory, assuming cold readers already know the writer's working code and vocabulary:

- Code symbols, acronyms, and variables appear with no introduction.
- Ordinary words carry hidden technical meanings without warning, such as "lookahead" meaning a fixed count of upcoming items checked before a choice.
- Two distinct concepts share one word, or one value switches names halfway through.
- Unexplained hardcoded values (magic numbers) appear with no math showing where they came from.
- Sentences recite recent code edits before explaining how the current system works.

Second, one-pass leaf prose flips detail depth upside down. Complex systems mix simple glue code (connecting code that only passes data between steps) with subtle, bug-prone rules. Casual drafting pads that glue code with filler or lists of what it does not do while glossing over tricky logic in one vague summary line.

Third, one-pass drafting from stale memory or uninspected assumptions produces fluent prose that omits edge cases or misstates how the real code behaves.

Finally, writer models often slip into fake-authoritative puffery: claiming one choice forces another when the two are independent, adding dramatic hype intensifiers, or stacking counts of unintroduced items in openings and headings.

### Blind spots in naive checks

Fluent next-word drafting creates no friction to warn the writer. Three common post-writing checks miss those same gaps because they preserve private context, review too loosely, or inspect only surface text:

- **Self-review:** The writer still holds missing facts in session memory and silently fills the exact gaps that stall cold readers.
- **Careless second agents:** Reviewers sharing writer chat history miss the same unspoken assumptions. Even fresh reviewers excuse early gaps using later text and approve generic bucket headings under easy yes/no prompts.
- **Surface text scripts:** Markdown regex and word-count scripts check only surface traits like line length or punctuation. Blind to meaning, they miss logic gaps while pushing writers to distort plain prose.

## 2. Five-step verification method

Paired live files updated in place every round and five ordered steps fix structural and technical flaws outside writer session memory.

### Paired live files

At startup, the loop announces the paths of both live files (the prose draft and the live point tree) so the human can watch live updates at any time. Before the first audit, the loop either seeds both from an existing draft by extracting its initial point tree, or builds both from verified code facts.

The two live files separate structural checking from readable prose. The live point tree holds a compact, mind-map-style outline of short points, concepts, or steps (about 6 to 15 words each) with body prose removed. That outline supports quick flow checks, cheap outline comparisons, and prose-to-tree audits. The prose draft uses short, calm single-concept headings and conveys the tree's logic without matching it word for word. Review passes still audit its individual paragraphs and sentences.

### Five-step verification loop

Across both live files, Steps 1 and 2 define the structural and technical checks. Step 3 audits every scale to pick at most three top-impact problems, and Step 4 repairs them at their exact scale. Step 5 repeats the loop, enforces quality guards, and maintains those checks across rounds.

#### Step 1: Pyramid recall and filtering

Step 1 pairs a blank-session recall agent (a fresh agent with no prior chat or repository history) with a small second blank-session filter agent. The first agent recalls Barbara Minto's _The Pyramid Principle_ freely from training data so a narrow prompt summary does not bottleneck Minto's logical checks. Recall turns Minto's four rules into operational tests:

- **Governing point and simplicity:** Compress or split any block lacking one clear, checkable point (such as an empty topic label, stuffed multi-item heading, or stacked-caveat sentence) before reviewers judge its links.
- **Vertical summary alignment:** Read upward, child points add up directly to the parent. Read downward, they answer its natural "Why?" or "How?" question at the right detail level (high-level ideas before full code).
- **Same-kind MECE grouping and item placement:** Test sibling categories by asking where each required concept fits. Any item fitting nowhere, or barely fitting, exposes a flawed split.
- **Logical ordering:** Verify siblings follow a valid deductive chain (premise to conclusion with no skipped links) or an inductive sequence (time or cause order, structural parts order, or ranked importance).

The second blank-session agent applies a **subtractive pitch filter** to that recalled checklist. It keeps Minto's structural and logical checks across every scale and drops only consulting-pitch rhetoric. Dropped rules include full-claim prose headings, persuasive pitch framing, and forced causal theses on neutral technical setup or breakdown sections.

#### Step 2: Extensible technical checks

Step 2 adds an extensible suite of domain-specific technical checks to the filtered Pyramid rules, starting with four core checks covering cold-reader clarity, matched depth, code accuracy, and honest tone.

##### Technical Check 1: Cold-reader clarity

Technical Check 1 keeps every term, number, name, and system baseline self-contained for cold readers without stuffing prose with parentheticals:

- **Prerequisites:** Put only genuine background prerequisites in one short, optional Assumed header line at the top, omitting large symbol glossaries.
- **Plain roles first:** Drop incidental code symbols unnecessary for later points and state their roles in plain words so they do not trigger cascading inline definitions.
- **Term definitions:** Explain every remaining symbol, acronym, variable, or ordinary word with a hidden technical meaning at or before first use. Group batches of parallel terms into compact bullets or a table.
- **Numbers, names, and baseline:** Derive non-obvious numbers from formulas at or before first use, keep one consistent name per value, and explain how the current system works before proposed changes.

##### Technical Check 2: Matched depth

Technical Check 2 governs how much low-level detail enters each block while leaving overall document depth open to the reader's task.

###### Consistent local depth

Inside each block, detail depth must match logic difficulty at one consistent level. Put core ideas before full code, and trim filler or irrelevant negatives around simple glue code. Move deeper mechanics into subordinate blocks so high-level architecture never mixes with low-level byte details in one sentence. Focus prose on how and why mechanisms work. Place exhaustive field or flag catalogs in compact tables, and drop unneeded trivia.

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

###### Keeping verified prose concise

Verifying low-level code stays separate from dumping every verified detail into final prose. Once verbose passages (simple glue code, boilerplate narration, or field trivia) check out against real code, compress them locally into clear points and plain causal sentences. Then re-verify cold-reader clarity and code accuracy. Compression must preserve concrete numeric proofs wherever naive logic fails on subtle timing, boundary, concurrency, or math rules.

When splitting dense sentences, move caveats into separate follow-up sentences and trim minor details so total draft length stays bounded.

**The shorter-tie rule:** Whenever two versions preserve the same agreed target depth, verified facts, edge cases, and required walkthroughs, keep the shorter, easier-to-read version.

###### Human-steered overall depth

Overall target depth depends on the task and audience. Because no fixed check holds a universal detail ceiling, human feedback steers overall depth whenever the prompt leaves it open.

##### Technical Check 3: Code accuracy

Technical Check 3 verifies every formula, boundary condition, and behavioral claim directly against the real codebase and specifications. If the human supplies an explicit concept list (topics the draft must cover), Check 3 verifies every listed item too.

##### Technical Check 4: Honest tone

Technical Check 4 keeps technical prose matter-of-fact even when writer models drift toward executive posturing:

- **Earned causality only:** Assert causal necessity ("A forces or dictates B") only when A genuinely leaves no other valid design choice. Describe independent design axes or trade-offs plainly without invented causal glue.
- **Plain boundaries without hype:** Replace dramatic intensifiers and sweeping guarantees ("ironclad", "eliminates all risk") with the exact factual boundary of what the mechanism does and does not guarantee.
- **Single-axis breakdowns without authority counts:** Introduce one clear classification at the parent node where it divides its children. Flag openings or headings that stack counts of unintroduced categories ("three planes, five layers, four tiers") to sound authoritative.

#### Step 3: Multi-agent review and defect selection

Step 3 turns the filtered Pyramid and technical checks into a ranked list of at most three problems to fix next. It combines role-split multi-agent review passes with deterministic helper scripts (scripts that always produce the same output for the same input), then pools verified findings to select the highest-impact fixes.

##### Multi-scale review passes

Three review passes audit every scale by pairing blank-session agents with repo-aware agents (agents carrying repository files, code, and prior-round history). Blank-session agents read cold and trip on unspoken leaps, while repo-aware agents catch subtle code rules and real edge cases. Each pass logs findings on its own **structured review sheet** (a fixed-field log recording hashes, defects, and block numbers) tagged with current file SHA-256 hashes. Those passes cover the whole file on short and medium drafts, or run across collapsed outlines and individual branches on long drafts.

###### Role-split passes

**Pass 1 (blind bottom-up -> Sheet 1):** Helper scripts withhold the live point tree, strip titles and Markdown headings while keeping any Assumed line, and stamp the input with the prose draft's SHA-256 hash. Reading only that heading-free text, a blank-session agent checks individual paragraphs and sentences before rebuilding each block's one-line point, a step called **reverse outlining**.

Pass 1 never guesses writer intent. It flags vague sentences, stacked caveats, stray filler, parenthetical-stuffed paragraphs, hype or unearned causal rhetoric, overpacked blocks, and blocks lacking one concrete point. It then groups valid points upward on Sheet 1 while logging prerequisites, comprehension gaps, and each term's first-use and explanation block numbers.

**Pass 2 (revealed-tree Pyramid and headings-only -> Sheet 2):** A second blank-session agent compares Sheet 1's unaltered rebuilt outline, a body-stripped **headings-only view** (all Markdown headings extracted with body prose removed), and the prose draft against the live point tree. Inspecting headings side by side exposes stuffed multi-item headings, lower-level details placed in upper headings, undefined terms inside headings, uneven sibling abstraction, generic bucket labels, and pitch-sentence headings that blend into full prose.

Pass 2 audits four additional structural dimensions before stamping Sheet 2 with both live-file hashes:

- **Tree fidelity and grouping:** Flags dropped or contradicted points and multi-branch sections flattened into long ungrouped paragraph walls.
- **Bidirectional vertical alignment:** Reading upward exposes bare parts lists like "Parser", "Scheduler", and "Storage" that jump across unrelated details; reading downward exposes single-path walkthroughs that omit error handling or concurrency.
- **Filtered Pyramid and tone rules:** Applies Step 1's filtered Pyramid checklist (including skipped steps) alongside Check 4's tone and authority-count rules.
- **Deletion test:** Asks what breaks in the parent if a paragraph is removed, cutting paragraphs that serve no parent purpose.

**Pass 3 (code-skeptic -> Sheet 3):** A repo-aware agent with codebase and specification access audits code accuracy, subtle code rules, full concept coverage, custom domain checks, and earned design causality against real system constraints. It also verifies complexity-matched local depth without assuming a universal detail ceiling. Because Pass 3 carries prior-round context, it can also give extra attention to recently edited passages and their neighboring seams before logging findings on Sheet 3.

###### Full-draft and zoomed views

On short and medium drafts, Passes 1 through 3 inspect the full stripped text, headings-only view, live point tree, and prose draft in one shot. On long drafts where a full tree exceeds working memory and a single pass suffers middle-section attention fatigue, **multi-level zoom** scales those three passes without losing Pass 1 blindness or global order checks. Zoomed-in branch views also offer a light way to inspect dense or recently rewritten sections closely. Multi-level zoom combines four views:

- **Zoomed-out macro checks:** Helper scripts collapse the live point tree to its top two levels below the root so Pass 2 reviewers audit macro flow and top-level grouping with leaf bullets hidden.
- **Zoomed-in Pass 1 (strictly blind):** Helper scripts slice one branch at a time. Pass 1 receives only the Assumed line, a flat glossary of terms defined in earlier branches (with zero headings or tree nodes), and the branch's heading-stripped prose stamped with full-draft global block numbers.
- **Zoomed-in Passes 2 and 3 (scoped context and cleanup):** Passes 2 and 3 receive the branch's full prose, Markdown headings, live point-tree slice, and parent chain up to the root. Pass 2 also receives Sheet 1's rebuilt outline. For dense or tangled branches, helper scripts supply a temporary single-round branch outline file that is spliced back into the main live point tree and deleted before the next Step 3 audit.
- **Global Sheet 1 merge:** Helper scripts merge all per-branch Sheet 1 records so prerequisite and term order checks still run globally across the full draft.

##### Deterministic helper scripts

Deterministic helper scripts prepare those stripped, headings-only, and zoomed review views. For verification, they enforce only rules passing two strict tests: every flagged case must always be a real mistake with no valid exceptions, and code must verify the relevant structured sheet field 100% reliably. Four bookkeeping checks pass that bar across Sheets 1 through 3:

- **Exact live-file hash match:** Sheets 1 through 3 must match the prose draft's SHA-256 hash, and Sheet 2 must match the main live point-tree hash. Scripts reject any mismatched sheet as stale.
- **Strict prerequisite and term order:** Using Sheet 1 global block numbers, scripts verify across the full draft that prerequisites precede dependent blocks and every non-trivial term (outside the Assumed line) is explained at or before first use.
- **Explicit concept-list coverage:** When the human gives an explicit concept list, the review sheets must mark every item clearly explained, with no missing or guessed items.
- **Zero open defects:** Sheets 1 through 3 must list zero open structural, clarity, tone, or accuracy defects.

Helper scripts exclude brittle surface rules (word counts, line caps, regexes) because those rules falsely reject valid tables, quoted bad drafts, and parallel sections. Leaving prose-quality judgment to agent reviewers keeps helper scripts trustworthy.

##### Defect pooling and priority selection

On any stale hash, Step 3 reruns the affected pass (followed by Pass 2 whenever Pass 1 reruns) and rechecks refreshed sheets until all hashes match. It then merges all remaining sheet and bookkeeping failures into one defect pool.

The human can watch both live files at any time and add confidence-weighted items to that pool. High-confidence issues take top priority. Rough feelings ("something feels off here") carry lower weight yet stay in the pool so later rounds can explore cleaner options once top defects clear.

From that pool, Step 3 selects at most the **three highest-impact problems** to prevent scattered band-aid patches on a broken outline. **Blast radius** measures impact: how badly an unfixed defect breaks reader understanding, or how much downstream prose a fix must rewrite. Higher-level Pyramid breaks usually outrank leaf flaws because reorganizing a parent rewrites the leaves beneath it and reshapes the whole story. Lower-level flaws jump ahead only when their blast radius spreads beyond one leaf: a false core fact disproving an upper point, an undefined term reused across blocks, or an unfocused paragraph stopping parent review. Once upper defects clear, isolated leaf flaws are selected directly.

#### Step 4: Scale-matched defect repair

Step 4 fixes each selected problem at its exact scale, from the whole outline down to one paragraph or sentence. For simple local bugs under a sound parent, it applies **directed tree-edit operators**, single-shot local edits to one outline node or sibling order. For harder splits or vague flat dumps, it runs **diverge-and-converge** rebuilding, generating competing candidates in parallel and selecting the simplest valid winner to escape the first-framing trap of patching one draft in place.

##### Repair tactics

Step 4 matches the repair tactic to the structural failure:

- **Directed tree-edit operators:** Use direct edits when Sheet 1 or Sheet 2 flags a clear local node or ordering bug under a parent whose grouping already passes Pass 2. Apply one edit to the live point tree and its matching prose block: **split** packed nodes, **merge** duplicates, **reorder** broken chains, or **promote or demote** misplaced nodes.
- **Escalation to diverge-and-converge:** Step 4 escalates whenever Pass 2 flags a generic bucket parent, a vague flat dump of locally true facts, broken MECE or item placement, two or more structural defects under one parent, or a prior local edit that failed. Agents either **re-axis** (slice siblings along a fresh dimension) or run **bottom-up re-clustering** (regroup verified code facts from scratch into new categories). Both tactics stay scoped tightly to that failing parent's sub-tree so passing sibling branches remain intact.

During diverge-and-converge, Step 4 dispatches parallel agents to explore candidate **concept classifications** (slicing axes such as layer, lifecycle phase, stability boundary, or failure mode) or scoped bottom-up clusters. Agent count scales up on harder problems. Blank-session agents draft from verified code facts and the selected problems without seeing the old draft, while repo-aware agents draft code-valid candidates. Reviewers compare candidates side by side against structural and technical checks, with repo-aware reviewers rejecting any candidate that breaks real execution order or code dependencies. Convergence (the shorter-tie rule) and Technical Check 2 compression act as a subtraction filter. They keep a new classification only when it genuinely simplifies the child points, dropping invented taxonomy labels whenever plain direct points carry less cognitive load.

##### Repair sequence by defect scale

On major outline breaks across the whole tree or a large branch sub-tree, Step 4 separates outline settlement from prose rewriting across rounds. Agents iterate on short outline bullets across outline-only check-and-edit rounds, verifying filtered Pyramid logic, item placement, and real code dependencies. Existing prose stays untouched on disk as reference material. Once the updated live point tree settles with zero macro defects, writers rewrite each affected prose branch as a whole to convey the updated tree's logic and satisfy all structural and technical checks right away. On hard branches, writers draft competing prose versions.

When the live point tree holds and a defect sits inside an isolated leaf (a murky paragraph, stacked-caveat sentence, dense numeric trace, or awkward definition), Step 4 leaves the tree untouched. It runs diverge-and-converge directly on competing leaf rewrites, including locally compressing verified low-level passages. If concrete numbers or edge cases still expose a missing prerequisite or bad upper split, agents move up to update the affected live point-tree nodes first, then settle the paragraphs beneath them.

#### Step 5: Iterative looping and quality guards

Step 5 loops both live files back through Steps 3 and 4. It requires section-scoped passes on long drafts before stopping, enforces a minimum time target, and runs periodic maintenance to keep checks sharp and catch cross-round drift.

##### Section-scoped passes on long drafts

Macro outline rounds can leave local paragraph walls, stuffed headings, or multi-clause sentences inside individual sections of a long draft. Once macro outline defects clear on a long draft, Step 5 requires **parallel section-scoped `Step 3 -> Step 4 -> Step 3` passes** before stopping.

Each parallel worker pins its edits to one major section, auditing and repairing its local sub-tree, paragraph grouping, headings, and sentences. Workers reuse the top-level checks and read the rest of the draft read-only for term and flow context. This stops short of full five-step recursion: skipping duplicate Step 1 recall, separate sub-files, and nested Step 5 time targets avoids agent overhead and cross-section term drift. Whenever a local fix exposes a flaw that crosses section boundaries, the worker escalates that item back to the main live point tree. Once parallel section edits merge, Step 5 runs one whole-draft Step 3 check (including the headings-only view) to verify global term order, cross-section transitions, and zero open defects.

##### Minimum time target and stop rules

Using a **time budget as a rough minimum effort target** sets a floor against shallow single-pass exits, with no hard cutoff forcing a broken draft to ship:

- **Early clear:** If checks clear before target time, skip Step 4 and run fresh blank-session Step 3 checks to probe for missed flaws, off-scope low-level details, or repetition to compress.
- **Clean stop:** Once target time elapses, continue until all open problems clear, required long-draft section-scoped passes and their whole-draft merge check complete, and all four bookkeeping checks pass. Stop once those conditions hold to prevent endless nitpicking.
- **Stall escalation:** If rounds stall or oscillate between competing fixes, escalate to the human to pin the winning choice for later rounds.

##### Periodic maintenance

**Check and script maintenance:** Every few rounds, Step 5 refreshes the recalled Pyramid checklist together with its Step 1 subtractive pitch filter to strip any returning consulting-pitch mandates. It also audits helper scripts for bugs, such as a broken term-order check. Missed flaws let broken prose reach cold readers, and buggy scripts falsely block valid work, so Step 5 patches checklist gaps and fixes script bugs right away. Isolated agent false alarms on valid prose cost only a minor clarity rephrase, while softening a checklist rule after one complaint creates blind spots. Step 5 therefore holds checklist rules steady after isolated false alarms, relaxing a rule only when repeated false alarms cause cross-round churn.

**Blind milestone comparisons:** Periodically, a blank-session agent compares the current live files against an earlier milestone under the same agreed target depth and required concept scope. The two pairs are anonymized as `Version A` and `Version B`. Hiding which draft is newer exposes creeping repetition or off-scope bloat with zero recency bias. When both versions tie in clarity and accuracy, the reviewer applies the shorter-tie rule. Step 5 routes any detected regression into Step 3's defect pool without auto-reverting, preserving earlier accuracy fixes while Step 4 restores the simpler structure.
