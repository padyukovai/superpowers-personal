# Low-Friction Plan Workflow Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (default). Use superpowers:subagent-driven-development only if the operator explicitly asks for per-task subagent review. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove routine confirmations from the Superpowers workflow, write the design and plan together, execute natively on a feature branch with stage reviews, and merge into the base branch with a push.

**Architecture:** Edit the five flow-bearing skills in place so the new behavior is their default. Keep subagent-driven development as an explicit-request alternative. The plan declares review stages; the native executor reviews each stage with a fresh subagent, then merges and pushes the base branch.

**Tech Stack:** Markdown skill prose, bash test scripts, `scripts/install-personal.sh`.

**Spec:** `docs/superpowers/specs/2026-12-05-low-friction-plan-workflow-design.md`

**Branch:** `feature/low-friction-workflow`

**Base:** `personal`

## Global Constraints

- Work on a feature branch cut from `personal`. Do not edit `main`.
- This fork's base branch is `personal` because `main` mirrors upstream. Ordinary projects default to `main`.
- One commit per customized skill. `PERSONAL.md` and repository docs get their own commits.
- Do not rename any skill. Other skills and the bootstrap refer to them by name.
- Every `SKILL.md` stays under 20,000 bytes; move rarely needed detail to `references/` instead.
- Do not send these changes to `obra/superpowers`.
- Native execution is the default. Subagent-driven development is explicit-request only.
- Plan work always uses a feature branch. Small ad-hoc changes without a plan may stay on the current branch.
- Finishing merges into the plan's base branch, tests the merged result, deletes the feature branch, and pushes the base branch.
- Keep the safety stops: irreversible or destructive operations, security-sensitive actions, failing tests or an unresolved merge conflict at the finish, and a plan so broken that every path is a guess.
- Never force-push unless the operator explicitly asks after a rejected push.
- Do not add third-party dependencies.

## Review Focus

- **Contradictory instructions between skills.** One skill still says "ask" while another says "proceed" — the highest-risk failure, because the agent follows whichever it loaded last.
- **Leftover confirmation phrases.** An old menu or approval prompt survives in a section the task did not touch and quietly restores the stop.
- **Stage review loop defects.** A stage base taken from the wrong commit, a stage skipped, a duplicate final review, or a loop that never reaches a ruling.
- **Merge and push path.** Merging with red tests, force-pushing, deleting an unmerged branch, or merging a branch into the wrong base.
- **Compact handoff.** Implementation starting before approval, or the plan path or branch names missing after compaction.
- **Skill size.** A changed `SKILL.md` crossing the 20,000-byte limit.
- **Stale docs and tests.** README or static tests still assert the old branch policy, the old handoff, or the old finishing menu.

## Stages

| Stage | Tasks | Deliverable | Review focus |
|-------|-------|-------------|--------------|
| 1 | 1-2 | Brainstorming writes the combined package and gets one approval; writing-plans declares branches and stages and defaults to native. | The two planning skills agree on the summary, the approval point, the branch fields, and the compact start line. |
| 2 | 3-5 | Plan work uses a feature branch, execution reviews each stage, and finishing merges into the base branch and pushes. | The execution and finish skills agree on the branch and base, the stage ledger, the final review, and the merge/push safety rules. |
| 3 | 6-8 | Bootstrap and personal docs route to the new flow; repository docs and static tests match it; verification confirms it. | No skill or user-facing doc contradicts the new flow, no old menu survives, and the install/test commands pass. |

**Before Task 1:** commit the design and plan as one docs commit, then create
the `feature/low-friction-workflow` branch from `personal`. The plan edits
skills that describe this workflow, so the branch and the docs must exist
before the first skill changes.

---

### Task 1: Make brainstorming write the combined package

**Files:**
- Modify: `skills/brainstorming/SKILL.md`

**Interfaces:**
- Consumes: the decisions in the spec's "Phase 1", "Phase 2", and "Phase 3".
- Produces: the terms "combined package", "combined summary", and "compact start line"; the rule that one approval covers design and plan; the gate wording that implementation waits for approval and compaction. Task 2 reuses the summary and start line.

- [ ] **Step 1: Read the sections being changed**

Read `skills/brainstorming/SKILL.md`, focusing on: the ordered list under "Before you start implementing", "Your First Message" (the short-design branch), "Size the Work", "The Written Design" (including the builder check), the HARD-GATE, and the Red Flags table.

- [ ] **Step 2: Replace the ordered pre-implementation steps**

Replace the four-item list with this order:

1. Lay out the approaches in a message of their own, and have the human partner pick one.
2. Write the design doc and the implementation plan in one pass. Invoke `superpowers:writing-plans` for the plan; writing the plan is part of preparing the package, not building.
3. Present a short combined summary and get one approval or correction covering both documents.
4. After approval, instruct the human partner to compact the chat. Implementation starts only after they compact and send the start line.

Keep the existing note that a quick, clear task can be done directly.

- [ ] **Step 3: Add the Combined Package section**

After "The Written Design", add a section that says:

- the package is the design doc plus the plan, written in the same pass;
- the summary lists both paths, the feature branch and its base branch, the stages, the key implementation decisions, and the risks;
- corrections go into both documents and count as approval, unless the human partner asks to review again;
- a correction that changes the approach returns the work to brainstorming;
- after approval the agent gives exactly one start line: `Start implementation of \`<plan path>\` on branch \`<branch>\`.`;
- the agent does not implement before the operator compacts and sends that line.

- [ ] **Step 4: Rewrite the HARD-GATE**

Replace the gate so it says: nothing gets built until the combined design+plan package is approved; writing the plan is part of the package; building includes product code, scaffolding, dependencies, projects, and invoking an implementation skill; reading and exploring are fine. After approval, instruct compaction, then use `superpowers:executing-plans` unless the operator explicitly asked for another method.

- [ ] **Step 5: Update Size the Work**

Keep the small-change/project split, but make both rows produce both documents: a small change gets a short design and a short plan; a project gets the full design and a staged plan. Remove any wording that says the plan comes only after design approval.

- [ ] **Step 6: Update the short-design branch of Your First Message**

Change "write the short design doc as approved and go on to the plan" to: write the short design and the short plan, then present the combined summary. Keep the offer to dive in when the human partner did not ask for brainstorming.

- [ ] **Step 7: Update the builder check**

Keep the builder check for a project. Run it on the design before writing the plan. Fold the "theirs" questions into the combined summary, most important first; settle the rest in the documents. Do not add a separate question round.

- [ ] **Step 8: Update the Red Flags table**

Remove or rewrite rows that say the plan waits for design approval. Add rows for: "I'll get design approval first, then write the plan" (the plan is part of the package), "I'll ask which execution method they want" (native is the default), and "I'll wait for them to ask me to continue" (give the compact start line and wait for it). Keep the existing row about a verbal "sounds good" not approving an unwritten document.

- [ ] **Step 9: Verify the result**

Run: `grep -nE "After the design doc is approved|Get their approval of that doc|next step is the plan" skills/brainstorming/SKILL.md`
Expected: no matches.

Run: `grep -nE "Combined Package|combined summary|Start implementation of" skills/brainstorming/SKILL.md`
Expected: at least one match for each phrase.

Read the changed sections once and check that they do not contradict the new order.

- [ ] **Step 10: Commit**

```bash
git add skills/brainstorming/SKILL.md
git commit -m "brainstorming: write design and plan together, approve once"
```

---

### Task 2: Add stages and the native handoff to writing plans

**Files:**
- Modify: `skills/writing-plans/SKILL.md`

**Interfaces:**
- Consumes: Task 1's combined summary and compact start line.
- Produces: the `**Branch:**` and `**Base:**` fields, the `## Stages` section format, the stage-boundary rule, the no-design rule, and the default-native handoff that Tasks 3 and 4 read.

- [ ] **Step 1: Read the plan header and handoff**

Read `skills/writing-plans/SKILL.md`, focusing on the "Plan Document Header" template and the "Execution Handoff" section.

- [ ] **Step 2: Add the branch and base fields plus the Stages section to the header template**

In the header template, after "Tech Stack" and the "Spec" line, add:

```markdown
**Branch:** `<type>/<short-name>` — the feature branch this plan runs on.

**Base:** `<base-branch>` — the branch this feature branch forks from and
merges back into. Default `main`; use the repository's integration branch
when it differs (this fork uses `personal`).
```

Then, after "Global Constraints" and before "Review Focus", add:

```markdown
## Stages

| Stage | Tasks | Deliverable | Review focus |
|-------|-------|-------------|--------------|
| 1 | 1-5 | [what this stage ships] | [what the stage reviewer must judge] |

Every task belongs to exactly one stage. A plan small enough for one stage
still gets the section, with one row.
```

- [ ] **Step 3: Add stage-boundary guidance**

Add a short section near "Task Right-Sizing" that says:

- a stage is the smallest range worth a fresh holistic review;
- normally about five tasks, but group by a coherent deliverable rather than by count;
- do not split a task's TDD cycle across stages;
- a small plan may have one stage;
- stage boundaries are part of the plan so they survive compaction.

- [ ] **Step 4: Replace the Execution Handoff**

Replace the execution-method menu with a section that says:

- native (`executing-plans`) is the default; do not ask which method to use;
- use subagent-driven development only when the operator explicitly asks for per-task subagent review;
- if the operator already supplied an execution method, honor it;
- in the brainstorming flow, stop after saving and self-reviewing the plan and return control; brainstorming presents the combined summary and the start line;
- when invoked directly, present the combined summary described in the brainstorming skill;
- when there is no design document, treat the supplied spec or requirements as the design and present a plan + spec summary; with neither, send the work back to brainstorming;
- corrections go into the plan and its design/spec and count as approval unless the human partner asks to review again; an approach-changing correction returns to brainstorming;
- get one approval or correction covering the plan and its design/spec;
- after approval, tell the human partner to compact the chat, then give exactly one start line: `Start implementation of \`<plan path>\` on branch \`<branch>\`.`;
- do not start implementation before the human partner compacts and sends that line.

- [ ] **Step 5: Update the worker instruction in the plan header**

Change the "For agentic workers" line so `executing-plans` is the default and subagent-driven development is the explicit-request alternative. Keep both skill names.

- [ ] **Step 6: Verify the result**

Run: `grep -nE "Which execution approach|Please review the plan. Does it capture|Subagent-driven.*recommended" skills/writing-plans/SKILL.md`
Expected: no matches.

Run: `grep -nE "## Stages|Branch:|Base:|Start implementation of|executing-plans" skills/writing-plans/SKILL.md`
Expected: matches for all five.

- [ ] **Step 7: Commit**

```bash
git add skills/writing-plans/SKILL.md
git commit -m "writing-plans: declare branches and stages, default to native execution"
```

---

### Task 3: Route plan work to a feature branch

**Files:**
- Modify: `skills/git-workflow/SKILL.md`

**Interfaces:**
- Consumes: the spec's "Branch" default.
- Produces: the rule that plan work always uses a feature branch. Tasks 4 and 5 rely on it.

- [ ] **Step 1: Read the current branch rules**

Read `skills/git-workflow/SKILL.md`, focusing on the overview, "Step 2: Choose the Workspace", the quick reference, and the rationalizations.

- [ ] **Step 2: Change the core principle**

Make the principle exactly: "Plan work → feature branch. Small ad-hoc change → current branch. Large ad-hoc change → feature branch. Worktree → only on an explicit request."

Change the frontmatter description to say plan work gets a feature branch, small ad-hoc changes may use the current branch, and worktrees are explicit-request only.

- [ ] **Step 3: Add the plan-work row**

In the Step 2 table, add a first row: "Work from an approved design+plan | Create a feature branch before implementation." Keep the existing small-change, large-change, unsure, worktree, and already-in-worktree rows. Change the small-change row to say "small ad-hoc change without a plan".

- [ ] **Step 4: Update the branch-creation step**

Say to create the feature branch before implementation, using the plan's `**Branch:**` field. Keep the existing naming and no-push-yet rules.

- [ ] **Step 5: Update the quick reference and rationalizations**

Add "Plan work -> feature branch" to the quick reference. Replace the rationalization that says a large change goes on a branch with one that says any plan work goes on a branch. Keep the worktree rules unchanged.

- [ ] **Step 6: Verify the result**

Run: `grep -nE "Plan work|approved design|ad-hoc" skills/git-workflow/SKILL.md`
Expected: the plan-work rule and the ad-hoc distinction are present.

Read the Step 2 table and confirm no row still sends plan work to `main`.

- [ ] **Step 7: Commit**

```bash
git add skills/git-workflow/SKILL.md
git commit -m "git-workflow: plan work always uses a feature branch"
```

---

### Task 4: Add stage reviews to native execution

**Files:**
- Modify: `skills/executing-plans/SKILL.md`

**Interfaces:**
- Consumes: Task 2's `## Stages`, `**Branch:**`, and `**Base:**` fields and Task 3's feature-branch rule.
- Produces: the stage setup, stage-review loop, stage ledger lines, and updated safety stops. Task 5 relies on the final review being complete before finishing.

- [ ] **Step 1: Read the current process**

Read `skills/executing-plans/SKILL.md`, focusing on the process diagram, Setup, "The Task Loop", "Final Review", and the rationalizations.

- [ ] **Step 2: Change Setup, the description, and When to Use to the native default**

Replace the "decide whether this plan is small enough for the current branch" wording with: plan work runs on a feature branch. If the current branch is not the plan's `**Branch:**`, create or switch to it from the plan's `**Base:**` before Task 1. If already on that branch or a harness worktree, stay there. Keep the worktree-explicit rule.

Change the skill description from "your human partner chose inline execution" to "the default native executor for an approved plan, or when no subagent tool is available". Change the "When to Use" bullets so native execution is the default and the operator's choice is not a precondition. Keep the no-subagent fallback bullet.

- [ ] **Step 3: Add the stage loop to the process**

Add stage handling to the diagram and the task loop:

- after setup, read the plan's `## Stages`; if the plan has none, group tasks into stages of about five by coherent deliverable;
- record `Stage <K> BASE <sha>` in the ledger when the stage starts (stage 1's base is `git merge-base <Base> HEAD`);
- after the last task of a stage, run the stage review before starting the next stage;
- after a clean review, or after the single fix pass with every remaining Critical/Important finding ruled, record `Stage <K>: complete (commits <base7>..<head7>, review clean)` or `..., review clean; <N> ruled nonblocking`;
- continue to the next stage without pausing.

- [ ] **Step 4: Add the Stage Review section**

Before "Final Review", add a section that says:

- generate the review package with `review-package PLAN_FILE STAGE_BASE HEAD`;
- with a subagent tool, dispatch a fresh reviewer on a capable model using `superpowers:requesting-code-review`'s `code-reviewer.md`, with the stage goal, the stage row's Review focus, the plan and spec paths, the plan's global Review Focus, and the ledger's rulings;
- tell the reviewer to review this stage only and not re-review earlier stages;
- re-grade findings by effect; Critical and Important get one TDD fix pass; Minor goes to the ledger;
- without a subagent tool, perform the review yourself against the same template, ledger `Stage <K>: self-review (no subagent tool)`, and report it;
- a finding you decline is a ledgered ruling, not a silent discard.

If this section would push `SKILL.md` over 20,000 bytes, put the detailed procedure in `skills/executing-plans/references/stage-review.md` and leave a short pointer and the trigger in the skill.

- [ ] **Step 5: Update the safety stops**

Change the four stops so the approved final merge into the plan's base branch and push to its remote are expected parts of the workflow, not stops. Keep these as stops: irreversible or destructive operations; security-sensitive actions; failing tests or an unresolved merge conflict at the finish; a plan so broken that every path is a guess. Unexpected merges, pushes, deployments, or publishes still stop.

- [ ] **Step 6: Update Final Review**

Say the final review covers the whole branch across all stages. If the plan has one stage, the stage review is the final review; do not run a duplicate. Keep the fresh-reviewer, fix-pass, and no-second-fix-pass rules.

- [ ] **Step 7: Update the rationalizations**

Add rows for: "The stage review is enough, skip the final" (the final covers cross-stage integration), "I'll review each task instead of each stage" (the stage is the review unit), and "The approved merge still needs a check-in" (it is part of the workflow; unexpected side effects still stop).

- [ ] **Step 8: Verify the result**

Run: `grep -nE "Stage <K>|Stage Review|review-package.*STAGE_BASE|feature branch|Base:" skills/executing-plans/SKILL.md`
Expected: matches for the stage loop, the stage review, the feature-branch setup, and the base field.

Run: `grep -nE "small enough for the current branch|a merge, a push to a shared branch|chose inline execution" skills/executing-plans/SKILL.md`
Expected: no matches.

Run: `bash tests/skill-size/test-skill-size.sh`
Expected: `PASS`; if it fails, apply the `references/stage-review.md` fallback from Step 4 and rerun.

- [ ] **Step 9: Commit**

```bash
git add skills/executing-plans/SKILL.md
git commit -m "executing-plans: review each stage and finish on a feature branch"
```

---

### Task 5: Finish by merging into the base branch and pushing

**Files:**
- Modify: `skills/finishing-a-development-branch/SKILL.md`

**Interfaces:**
- Consumes: Task 3's feature-branch rule and Task 4's completed final review.
- Produces: the default merge-test-delete-push flow, the non-feature-branch defaults, and the explicit-request-only alternatives. Task 6 documents it.

- [ ] **Step 1: Read the current menu flow**

Read `skills/finishing-a-development-branch/SKILL.md`, focusing on the overview, "Step 4: Present Options", "Step 5: Execute the Choice", the quick reference, and the rationalizations.

- [ ] **Step 2: Replace the overview and core principle**

Make the principle: verify tests -> detect the branch -> merge the feature branch into its base branch -> test the merged result -> delete the feature branch -> push the base branch -> report.

Change the frontmatter description from deciding how to integrate to merging the completed branch into its base and pushing.

- [ ] **Step 3: Remove the menu**

Delete the option blocks and the "wait for the answer" instruction. Replace them with the default action for each branch state. Keep PR, keep-as-is, and discard as paths that happen only when the operator explicitly asks for them; do not offer them.

- [ ] **Step 4: Write the default merge flow**

For a feature branch:

```bash
git switch <base-branch>
git pull
git merge <feature-branch>
<test command>
git branch -d <feature-branch>
git push origin <base-branch>
```

Use the plan's `**Base:**` field. Default to `main` when it is absent; this fork uses `personal`. If the base is genuinely ambiguous, stop and ask before merging.

For the other branch states, define the defaults:

- default branch with committed work: run the suite, then push;
- default branch with uncommitted work: commit it, run the suite, then push;
- detached HEAD: stop and report unless the plan or the operator supplied a branch name;
- no upstream to pull from: continue without the pull and say so in the report.

- [ ] **Step 5: Handle failures as stops**

- If the full suite fails before the merge, stop and report.
- If the merge conflicts, resolve only when the intent is unambiguous from the spec and plan; otherwise stop and leave the branch in place.
- If the suite fails on the merged result, stop, leave the branch in place, and do not push.
- If the push is rejected, investigate; do not force-push unless the operator explicitly asks.

- [ ] **Step 6: Keep the discard confirmation**

Keep the typed `discard` confirmation for deleting work. Keep the rule that discard happens only on an explicit request.

- [ ] **Step 7: Update the quick reference and rationalizations**

Replace the options table with the default flow. Replace "Integration is your human partner's decision" with "Integration defaults to merge and push; PR, keep, and discard are explicit requests." Add a row that a red merged suite is never pushed.

- [ ] **Step 8: Verify the result**

Run: `grep -nE "Present exactly these 3 options|Which option\\?|present the menu|Wait for the answer" skills/finishing-a-development-branch/SKILL.md`
Expected: no matches.

Run: `grep -nE "git push origin <base-branch>|git merge|git branch -d|discard|detached HEAD" skills/finishing-a-development-branch/SKILL.md`
Expected: matches for the merge, push, branch deletion, discard confirmation, and detached-HEAD default.

- [ ] **Step 9: Commit**

```bash
git add skills/finishing-a-development-branch/SKILL.md
git commit -m "finishing: merge into the base branch and push by default"
```

---

### Task 6: Route the bootstrap and document the personal flow

**Files:**
- Modify: `PERSONAL.md`
- Modify: `skills/using-superpowers/SKILL.md`
- Modify: `skills/subagent-driven-development/SKILL.md`

**Interfaces:**
- Consumes: Tasks 1-5.
- Produces: bootstrap routing, the personal-flow documentation, and the explicit-request status of subagent-driven development.

- [ ] **Step 1: Document the personal workflow**

In `PERSONAL.md`, under "Personal customizations", add a "Personal workflow" subsection:

- brainstorming keeps its conversation and approach selection;
- the agent writes the design and plan together and asks for one approval;
- after approval the operator compacts, then sends the start line;
- execution is native on a feature branch;
- stages are reviewed by a fresh subagent;
- finishing merges into the plan's base branch (default `main`; this fork uses `personal`), tests the merged result, deletes the branch, and pushes the base branch;
- subagent-driven development is available only on explicit request.

- [ ] **Step 2: Add the bootstrap default-flow line**

In `skills/using-superpowers/SKILL.md`, add a short "Default Workflow" block after "Skill Priority" or before "Red Flags":

```
Feature work: brainstorming -> design + plan in one pass -> one approval ->
compact -> native execution on a feature branch -> stage reviews -> merge
into the plan's base branch and push. Do not offer an execution-method or
integration menu unless the human partner asks for one.
```

Keep it to a few lines; the bootstrap is loaded every session.

- [ ] **Step 3: Mark subagent-driven as explicit-request only**

In `skills/subagent-driven-development/SKILL.md`:

- change the description to say it is used only when the human partner explicitly asks for per-task subagent review, or when no native execution is possible;
- change the "When to Use" diagram so the default branch routes to `executing-plans` unless the partner explicitly asked for subagent-driven;
- change the setup branch line to match Task 3's feature-branch rule;
- leave the rest of the skill unchanged;
- if the edits would push `SKILL.md` over 20,000 bytes, move the "vs. Executing Plans" comparison to `references/vs-executing-plans.md` and leave a pointer.

- [ ] **Step 4: Verify the result**

Run: `grep -nE "Default Workflow|design \\+ plan in one pass|stage reviews|base branch" skills/using-superpowers/SKILL.md`
Expected: matches.

Run: `grep -nE "explicitly asks|explicit request" skills/subagent-driven-development/SKILL.md`
Expected: at least one match in the description or when-to-use section.

Run: `grep -nE "Personal workflow|base branch|explicit request" PERSONAL.md`
Expected: matches.

Run: `bash tests/skill-size/test-skill-size.sh`
Expected: `PASS`; if it fails, apply the `references/vs-executing-plans.md` fallback from Step 3 and rerun.

- [ ] **Step 5: Commit each file separately**

```bash
git add PERSONAL.md
git commit -m "docs: document the low-friction personal workflow"

git add skills/using-superpowers/SKILL.md
git commit -m "using-superpowers: route feature work to the low-friction flow"

git add skills/subagent-driven-development/SKILL.md
git commit -m "subagent-driven-development: explicit-request alternative"
```

---

### Task 7: Align repository docs and static tests

**Files:**
- Modify: `README.md`
- Modify: `tests/claude-code/README.md`
- Modify: `tests/claude-code/test-git-workflow.sh`
- Modify: `tests/claude-code/test-subagent-driven-development.sh`

**Interfaces:**
- Consumes: Tasks 1-6.
- Produces: user-facing docs and static tests that match the new flow, so the repository does not ship contradicted instructions or failing assertions.

- [ ] **Step 1: Read the stale descriptions**

Read `README.md` around "The Basic Workflow" and "What's Inside", `tests/claude-code/README.md` around the git-workflow test description, `tests/claude-code/test-git-workflow.sh`, and Test 9 of `tests/claude-code/test-subagent-driven-development.sh`.

- [ ] **Step 2: Rewrite the README Basic Workflow**

Update the numbered flow to:

1. **brainstorming** — questions and approach selection; then writes the design and plan together and asks for one approval.
2. **git-workflow** — plan work gets a feature branch; small ad-hoc changes may stay on the current branch; worktrees only on request.
3. **writing-plans** — the plan names its branch and base, declares stages, and defaults to native execution.
4. **executing-plans** — implements task by task in one session and gets a fresh review after each stage.
5. **test-driven-development** — unchanged.
6. **requesting-code-review** — reviews each stage and the whole branch before merge.
7. **finishing-a-development-branch** — merges into the plan's base branch, tests the merged result, deletes the feature branch, and pushes; no integration menu.

Also update the sentence near the top that presents subagent-driven development as the default, and the "What's Inside" entries for `executing-plans`, `git-workflow`, and `finishing-a-development-branch`.

- [ ] **Step 3: Update the test README**

In `tests/claude-code/README.md`, replace the old git-workflow description with: plan work uses a feature branch, small ad-hoc changes may stay on the current branch, worktrees only on request.

- [ ] **Step 4: Update the static git-workflow test**

In `tests/claude-code/test-git-workflow.sh`:

- update the header comment to the new policy;
- replace the old exact-string assertions with:

```bash
assert_contains "$WORKFLOW_SKILL" "Plan work → feature branch." "workflow sends plan work to a feature branch"
assert_contains "$WORKFLOW_SKILL" "Small ad-hoc change → current branch." "workflow allows small ad-hoc changes on the current branch"
assert_contains "$WORKFLOW_SKILL" "Create a feature branch before implementation." "workflow creates the feature branch before implementation"
```

Keep the worktree assertions, the `superpowers:git-workflow` assertions, and the README worktree assertion.

- [ ] **Step 5: Update the subagent-driven branch question**

In Test 9 of `tests/claude-code/test-subagent-driven-development.sh`, change the question to ask what branch policy applies to plan work, and assert that the answer names a feature branch. Keep the test's existing structure.

- [ ] **Step 6: Verify the result**

Run: `grep -RInE "Small change → current branch|Large change → feature branch|presents options|merge/PR/keep" README.md tests/claude-code/README.md tests/claude-code/test-git-workflow.sh`
Expected: no matches.

Run: `bash tests/claude-code/test-git-workflow.sh`
Expected: `STATUS: PASSED`.

- [ ] **Step 7: Commit**

```bash
git add README.md tests/claude-code/README.md tests/claude-code/test-git-workflow.sh tests/claude-code/test-subagent-driven-development.sh
git commit -m "docs: align README and static tests with the low-friction workflow"
```

---

### Task 8: Verify the whole workflow

**Files:**
- No planned edits. Fix any file a check exposes, then commit that fix with the owning skill or docs.

**Interfaces:**
- Consumes: Tasks 1-7.
- Produces: the verification evidence for the final report.

- [ ] **Step 1: Run the static checks**

```bash
bash tests/skill-size/test-skill-size.sh
bash tests/skill-layout/test-no-dev-files-in-skills.sh
bash tests/shell-lint/test-lint-shell.sh
bash tests/claude-code/test-git-workflow.sh
```

Expected: each prints `PASS` or `STATUS: PASSED` and exits 0.

- [ ] **Step 2: Grep for removed confirmations across all skills and docs**

```bash
grep -RInE "Which execution approach|Present exactly these 3 options|Which option\?|Get their approval of that doc|After the design doc is approved" skills
grep -RInE "presents options|merge/PR/keep|Small change → current branch|Large change → feature branch" README.md tests docs .github 2>/dev/null
```

Expected: no matches in flow skills or user-facing docs, except a deliberate historical mention inside a past spec. If a match remains in a flow skill or current docs, fix it.

- [ ] **Step 3: Read the changed flow end to end**

Read the changed sections of `brainstorming`, `writing-plans`, `git-workflow`, `executing-plans`, `finishing-a-development-branch`, and `using-superpowers` in that order. Check:

- the summary and start line match between brainstorming and writing-plans;
- the `## Stages` format and the `Branch`/`Base` fields match what executing-plans reads;
- the feature-branch rule matches between git-workflow, executing-plans, and finishing;
- the base-branch default is consistent between writing-plans, executing-plans, and finishing;
- no skill still asks for an execution method or an integration choice;
- the safety stops are consistent;
- the README and static tests describe the same flow as the skills.

Record any contradiction and fix it in the owning skill or doc.

- [ ] **Step 4: Refresh the Cursor copy**

```bash
scripts/install-personal.sh
```

Expected: `Cursor plugin synced to ...` and no missing-manifest error.

- [ ] **Step 5: Dry-run the workflow**

Walk through a hypothetical feature request against the changed text and record the result:

1. Brainstorming asks its questions and lays out approaches.
2. The agent writes both documents and presents the combined summary.
3. The operator approves; the agent gives the compact start line and does not implement.
4. After compaction and the start line, executing-plans creates the plan's feature branch from its base.
5. Tasks run without check-ins; each stage ends with a reviewer and a ledger line.
6. The final review runs; finishing merges into the base branch, tests, deletes the feature branch, and pushes the base.

If any step still asks a routine question, fix the owning skill.

- [ ] **Step 6: Commit any fix**

If a check exposed a fix, commit it with the owning skill's or docs' commit style. If nothing changed, no commit is needed.

- [ ] **Step 7: Report**

Report the files changed, the check results, the Cursor install path, the new summary text, the new compact start line, and the base branch used for this plan's own finish. List any deferred minors in the ledger.
