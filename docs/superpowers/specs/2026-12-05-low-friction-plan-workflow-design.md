# Low-Friction Plan Workflow Design

**Date:** 2026-12-05
**Status:** proposed
**Scope:** personal fork, `personal` branch

## Intent and why

The current workflow stops the operator at several routine points: after the
design doc, before choosing an execution method, and again when deciding how
to integrate the branch. Each stop costs attention but rarely changes what
gets built. The operator wants that attention spent on the design
conversation and on one review of the combined design and plan, not on
"should I continue?" prompts.

The workflow should make routine decisions itself and record them. Only
choices that genuinely change what gets built, and irreversible or
safety-critical actions, should reach the operator.

## Goals

- One approval point after brainstorming: a combined design doc and
  implementation plan.
- No execution-method menu. Native execution (`executing-plans`) is the
  default.
- Plan work always happens on a feature branch.
- The plan declares review stages (roughly five tasks each, grouped by
  meaning); a fresh subagent reviews each stage.
- Finishing means merging the feature branch into its base branch, testing
  the merged result, deleting the branch, and pushing the base branch.
- Preserve the safety stops that protect irreversible work.

## Non-goals

- Removing the brainstorming conversation, its questions, or the approach
  selection.
- Removing code review gates.
- Changing the internals of subagent-driven development. It stays available,
  but only on explicit request.
- Sending fork-specific changes upstream.
- Automating chat compaction.

## Anti-goals

- Starting implementation before the combined package is approved.
- Silently deviating from the plan.
- Merging or pushing with a red test suite.
- Force-pushing or discarding work without an explicit request.
- Removing safety stops in the name of "fewer confirmations".

## Constraints

- The personal fork is the source of truth. Edit skills here, never in the
  generated Cursor copy.
- Work on the `personal` branch. Keep one commit per customized skill.
- Skill names stay stable; other skills and the bootstrap refer to them by
  name.
- Every `SKILL.md` stays under 20,000 bytes.
- The Cursor copy is refreshed with `scripts/install-personal.sh`.
- Compaction is a manual operator action. The workflow can instruct it, not
  perform it.

## Approaches considered

### A. Edit the existing flow skills in place (chosen)

Change `brainstorming`, `writing-plans`, `executing-plans`, `git-workflow`,
and `finishing-a-development-branch` so the new behavior is the default.
Keep `subagent-driven-development` as an explicit alternative.

**Why:** the fork already loads these skills, and they are the source of
truth. One set of instructions means no routing ambiguity. Changes stay
reviewable as one commit per skill.

### B. Add a personal wrapper skill that overrides the flow

Create a new skill that tells the agent to ignore the handoff sections of the
other skills and follow the personal flow.

**Why not:** the original skills still load and still contain the old
questions. The agent would have to reconcile contradictory instructions on
every run. Wrapper skills also drift as upstream skills change.

### C. Minimal patch: only change the plan handoff and finishing menu

Leave the brainstorming gate and the branch choice alone.

**Why not:** the brainstorming gate still forces a separate design approval
before the plan exists, which is the main extra stop the operator wants
removed.

## The workflow

### Phase 0: Brainstorming

Unchanged in spirit. The agent asks questions, helps the operator think, lays
out the credible approaches in a message of their own, and gets a pick. This
is the one stage that keeps its conversational confirmations.

### Phase 1: Combined package

After the approach is chosen and the agent understands the work, it writes
both documents in one pass:

- design: `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`
- plan: `docs/superpowers/plans/YYYY-MM-DD-<topic>.md`

The plan uses the normal writing-plans structure. Its header names the
feature branch and its base branch, and it adds a `## Stages` section.
Writing the plan is part of preparing the package, not building.

For a project, the builder check runs on the design before the plan is
written. Its "theirs" questions, if any, are folded into the combined
summary instead of becoming a separate round.

### Phase 2: One approval

The agent presents a short implementation-focused summary:

- paths to both documents
- the feature branch name and its base branch
- the stages and what each one delivers
- the key implementation decisions
- the risks or things to watch

The operator approves both documents or gives corrections. Corrections are
applied to both documents and count as approval, unless the operator asks to
review again. A correction that changes the approach sends the work back to
brainstorming.

### Phase 3: Compact handoff

After approval, the agent does not start implementation. It gives the
operator one line to send after compaction:

```
Start implementation of `docs/superpowers/plans/<file>.md` on branch `<branch>`.
```

The operator compacts the chat, then sends that line. The plan and design on
disk are the durable handoff; conversation memory is not.

### Phase 4: Native execution on a feature branch

After the start line, the agent loads `executing-plans` and follows the plan
task by task. It creates or switches to the named feature branch before
implementation. It does not pause between tasks.

Routine ambiguities are ruled on and recorded in the ledger. The four safety
stops remain: irreversible or destructive operations, security-sensitive
actions, failing tests or an unresolved merge conflict at the finish, and a
plan so broken that every path is a guess.

### Phase 5: Stage reviews

The plan groups tasks into stages, roughly five tasks each, at boundaries
where a reviewer can judge a coherent working increment. At the end of each
stage the agent:

1. generates a review package from the stage base to `HEAD`;
2. dispatches a fresh reviewer subagent with the stage goal, the stage
   row's review focus, the plan and spec, the global Review Focus, and the
   ledger's rulings;
3. re-grades findings by effect;
4. fixes Critical and Important findings in one TDD pass;
5. records Minor findings in the ledger;
6. records the stage completion and continues.

Without a subagent tool, the agent performs the review itself against the
same reviewer template and says so in the final report.

A single-stage plan reviews that stage once; the stage review is the final
review.

### Phase 6: Final review and finish

After the last stage, the agent runs one whole-branch review across all
stages (skipped when a one-stage review already covered the whole branch).
Then `finishing-a-development-branch`:

1. runs the full test suite;
2. merges the feature branch into the plan's base branch (default `main`;
   this fork uses `personal`);
3. runs the full suite again on the merged result;
4. deletes the feature branch;
5. pushes the base branch;
6. reports what was merged and pushed.

There is no integration menu. A pull request, keeping the branch, or
discarding work happen only when the operator explicitly asks for them.

## Confirmation inventory

### Removed

- separate design-doc approval before the plan exists;
- "which execution method?" menu at plan handoff;
- "merge / PR / keep?" menu at finish;
- branch-choice question for plan work.

### Kept

- brainstorming questions and approach selection;
- one combined design+plan approval;
- safety stops;
- the typed `discard` confirmation for deleting work;
- a stop when tests fail or a merge is ambiguous.

## Defaults and rulings

- **Execution method:** native (`executing-plans`). Subagent-driven only on
  explicit request.
- **Branch:** any work that came from a design+plan gets a feature branch.
  Small ad-hoc changes without a plan may stay on the current branch.
- **Base branch:** the plan's `**Base:**` field. Default `main`; a
  repository that documents a different integration branch uses that. This
  fork uses `personal`, because `main` mirrors upstream.
- **Stages:** declared in the plan, normally about five tasks, grouped by a
  coherent reviewable deliverable. A small plan may have one stage.
- **Corrections:** applied to both documents and treated as approval unless
  the operator asks to review again.
- **Integration:** local merge into the plan's base branch, test the merged
  result, delete the feature branch, push the base branch. No PR unless
  asked.
- **Force-push:** never, unless the operator explicitly asks after a rejected
  push.
- **Commit granularity:** one commit per customized skill.

## Skill-by-skill changes

### `skills/brainstorming/SKILL.md`

- Replace the ordered pre-implementation steps: approaches, then combined
  design+plan, then one approval, then compact handoff.
- Add a "Combined Package" section with the summary format and the correction
  rule.
- Change the HARD-GATE to gate implementation on approval of the combined
  package. Writing the plan is explicitly allowed before approval.
- Scale the design/plan size table for small changes and projects.
- Keep the builder check; fold its "theirs" questions into the combined
  summary.
- Update the Red Flags table for the new ordering.

### `skills/writing-plans/SKILL.md`

- Add `**Branch:**` and `**Base:**` fields to the plan header template so
  both branch names survive compaction.
- Add a `## Stages` section to the plan header template.
- Add guidance for choosing stage boundaries.
- Replace the execution-method menu with the default-native handoff.
- In the brainstorming flow, stop after saving and self-reviewing the plan
  and return control; brainstorming owns the combined summary and the start
  line.
- When invoked directly, present the combined summary and apply the
  correction rule: corrections count as approval unless the operator asks to
  review again, and an approach-changing correction returns to
  brainstorming.
- When no design document exists, treat the supplied spec or requirements as
  the design and present a plan + spec summary. With neither, send the work
  back to brainstorming.
- Change the plan header's worker instruction to default to
  `executing-plans`.

### `skills/git-workflow/SKILL.md`

- Make plan work always use a feature branch.
- Update the description to match the new branch policy.
- Keep ad-hoc small changes on the current branch.
- Keep the worktree rule unchanged: only on explicit request.

### `skills/executing-plans/SKILL.md`

- Set up on a feature branch for plan work, using the plan's `**Branch:**`
  and `**Base:**` fields.
- Make native execution the default in the description and the when-to-use
  section, not a choice made at the handoff.
- Add the stage loop and stage review before the final review.
- Record stage bases and stage completions in the ledger. Stage 1's base is
  the merge-base with the plan's base branch.
- Update the safety stops so the approved final merge and push are expected,
  while unexpected merges or pushes still stop.
- Make the final review whole-branch across stages, or reuse the single-stage
  review.
- If the new content would push `SKILL.md` over 20,000 bytes, move the
  detailed stage-review procedure to
  `skills/executing-plans/references/stage-review.md` and leave a pointer in
  the skill.

### `skills/finishing-a-development-branch/SKILL.md`

- Replace the menu with the default merge-test-delete-push flow.
- Update the description from deciding how to integrate to merging into the
  base branch and pushing.
- Merge into the plan's `**Base:**` branch. Default to `main`; this fork uses
  `personal`.
- Define the default for every branch state: feature branch merges; the
  default branch commits dirty work, tests, and pushes; a detached HEAD
  stops and reports unless a branch name is known.
- Keep PR, keep-as-is, and discard as explicit-request-only paths.
- Handle merge conflicts and failed post-merge tests as stops.
- Never force-push.

### `skills/subagent-driven-development/SKILL.md`

- Mark it as an explicit-request alternative in its description and
  when-to-use routing.
- Keep its internals unchanged.
- Keep the edit net-neutral. If it would exceed 20,000 bytes, move the
  "vs. Executing Plans" comparison to `references/vs-executing-plans.md` and
  leave a pointer.

### `skills/using-superpowers/SKILL.md`

- Add a short default-workflow line so the bootstrap routes feature work to
  the new flow.

### `PERSONAL.md`

- Document the personal workflow, the base-branch rule, and the push default.

### Repository docs and static tests

- Update `README.md`'s "The Basic Workflow" and "What's Inside" entries so
  they describe the combined package, native execution, stage reviews, and
  merge-and-push finishing.
- Update `tests/claude-code/README.md`'s git-workflow description.
- Update `tests/claude-code/test-git-workflow.sh` so its exact-string
  assertions match the new git-workflow prose, and add an assertion for the
  plan-work feature-branch rule.
- Update `tests/claude-code/test-subagent-driven-development.sh`'s
  main-branch question so it expects a feature branch for plan work and a
  current branch only for ad-hoc small changes.

## Edge cases

- **Plan has one stage:** the stage review is the final whole-branch review;
  no duplicate review.
- **No subagent tool:** self-review against the reviewer template, recorded
  in the ledger and reported to the operator.
- **No design document when writing a plan:** the supplied spec stands in for
  the design; the summary covers the plan and spec. With neither, return to
  brainstorming.
- **Tests fail after merge:** stop, leave the feature branch in place, and
  report. Do not push.
- **Merge conflict:** resolve only when the intent is unambiguous from the
  spec and plan; otherwise stop and report.
- **Push rejected:** investigate; do not force-push.
- **Work is not on a feature branch at finish:** on the default branch,
  commit dirty work, test, and push; on a detached HEAD, stop and report
  unless a branch name is known.
- **Operator asks for subagent-driven:** honor it; its per-task reviews
  replace the stage reviews.
- **Operator asks for a PR:** honor it instead of merging locally.
- **Compaction happens before approval:** the documents are on disk; re-read
  them and present the combined summary before implementation.
- **Correction changes the approach:** return to brainstorming.
- **Skill size limit:** move rarely needed detail into `references/` rather
  than crossing 20,000 bytes.

## Verification strategy

- Static greps for removed phrases: execution-method menu, integration menu,
  and the old design-before-plan gate.
- Repo-wide greps for stale descriptions of the old flow in `README.md`,
  `tests/`, and `docs/`.
- Read-through of each changed skill to check for contradictions with the
  others.
- `tests/skill-size/test-skill-size.sh`
- `tests/skill-layout/test-no-dev-files-in-skills.sh`
- `tests/shell-lint/test-lint-shell.sh` (unchanged shell, but cheap)
- `tests/claude-code/test-git-workflow.sh` (static; no Claude session needed)
- `scripts/install-personal.sh` to refresh the Cursor copy.
- A dry-run walkthrough: feature request -> combined docs -> one approval ->
  compact line -> feature branch -> stages -> merge and push.
- Skill-behavior evals are not part of this change; they are slow and live in
  a separate harness.

## What is left to the builder

- Exact prose for each changed section.
- Exact wording of the combined summary and start line.
- Exact stage table format.
- Commit messages.
- Any helper script for stage bases. The design prefers ledger entries over
  a new script.
