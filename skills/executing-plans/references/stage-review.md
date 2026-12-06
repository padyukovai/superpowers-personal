# Stage Review

Read this when the last task of a stage is complete, before starting the
next stage.

## 1. Build the review package

Run

```bash
../../subagent-driven-development/scripts/review-package PLAN_FILE STAGE_BASE HEAD
```

by its absolute path, from the working tree you are executing in. It prints
the package file it wrote. `STAGE_BASE` is the commit recorded as
`Stage <K> BASE` in the ledger; stage 1 uses
`git merge-base <plan Base> HEAD`. If the plan has no `**Base:**`, use
`main`; this fork uses `personal`; otherwise use the repository's documented
integration branch.

## 2. Dispatch the reviewer

With a subagent tool, dispatch a fresh reviewer on a capable model using
superpowers:requesting-code-review's
[code-reviewer.md](../../requesting-code-review/code-reviewer.md). Give it:

- the review package path;
- the stage goal and the stage row's Review focus from the plan's
  `## Stages` table;
- the plan and spec paths;
- the plan's global Review Focus section, verbatim;
- a pointer to the ledger's `Ruling:` lines so it can weigh the calls you
  made;
- the instruction to review this stage's range only and not re-review
  earlier stages.

Specify the model explicitly; an omitted model inherits the session's.

## 3. Re-grade and act

The reviewer's severity labels are advice; the gate is yours. Re-grade each
finding by what a reasonable person using the software gets if it ships, not
by whether the plan names the trigger.

- **Critical and Important:** one fix pass. Write the test that reproduces
  the finding, watch it fail, make it pass, then run the whole suite.
- **Minor:** record `Stage <K>: minor (deferred): <one-liner>` in the ledger.
  Do not enter the fix pass.
- **Declined to judge:** rule on each line and ledger
  `Stage <K>: Ruling: <behavior> — <why it stands or is a finding> — <cost if wrong>`.
  It appears in Finish's rulings list.

A finding you decide not to fix is a ruling, not a silent discard. There is
no second fix pass and no cap: one fix pass, then every remaining
Critical/Important finding must be a ledgered ruling.

## 4. Record the stage

After a clean review, or after the fix pass with every remaining
Critical/Important finding ruled, append:

`Stage <K>: complete (commits <base7>..<head7>, review clean)`

or

`Stage <K>: complete (commits <base7>..<head7>, review clean; <N> ruled nonblocking)`

Then start the next stage by recording its BASE. Do not pause between
stages.

## Without a subagent tool

Read `code-reviewer.md` and perform the review yourself against the package,
as a separate pass after the last task's ledger line. Write
`Stage <K>: self-review (no subagent tool)` to the ledger, and say so in
your final message: a self-review by the author is weaker than a fresh
reviewer.
