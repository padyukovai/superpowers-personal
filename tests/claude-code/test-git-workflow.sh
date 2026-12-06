#!/usr/bin/env bash
# Static regression checks for the personal git-workflow policy:
# plan work on a feature branch, small ad-hoc changes on the current branch,
# worktree only on explicit request.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

WORKFLOW_SKILL="$REPO_ROOT/skills/git-workflow/SKILL.md"
FINISHING_SKILL="$REPO_ROOT/skills/finishing-a-development-branch/SKILL.md"
EXECUTING_SKILL="$REPO_ROOT/skills/executing-plans/SKILL.md"
SDD_SKILL="$REPO_ROOT/skills/subagent-driven-development/SKILL.md"
SDD_FINAL_REVIEW="$REPO_ROOT/skills/subagent-driven-development/references/final-review.md"
BOOTSTRAP="$REPO_ROOT/skills/using-superpowers/SKILL.md"
PLAN_SKILL="$REPO_ROOT/skills/writing-plans/SKILL.md"
REVIEW_SKILL="$REPO_ROOT/skills/requesting-code-review/SKILL.md"
RECEIVE_SKILL="$REPO_ROOT/skills/receiving-code-review/SKILL.md"

failures=0

assert_contains() {
    local file="$1"
    local pattern="$2"
    local label="$3"

    if grep -Fq "$pattern" "$file"; then
        echo "  [PASS] $label"
    else
        echo "  [FAIL] $label"
        echo "    Expected to find: $pattern"
        echo "    In file: $file"
        failures=$((failures + 1))
    fi
}

assert_not_contains() {
    local file="$1"
    local pattern="$2"
    local label="$3"

    if grep -Fq "$pattern" "$file"; then
        echo "  [FAIL] $label"
        echo "    Did not expect to find: $pattern"
        echo "    In file: $file"
        failures=$((failures + 1))
    else
        echo "  [PASS] $label"
    fi
}

echo "=== Git Workflow Policy Test ==="
echo ""

assert_contains "$WORKFLOW_SKILL" "Do not create a worktree on your own." "workflow forbids automatic worktrees"
assert_contains "$WORKFLOW_SKILL" "Plan work → feature branch." "workflow sends plan work to a feature branch"
assert_contains "$WORKFLOW_SKILL" "Create a feature branch before implementation." "workflow creates the feature branch before implementation"
assert_contains "$WORKFLOW_SKILL" "Small ad-hoc change → current branch." "workflow allows small ad-hoc changes on the current branch"
assert_contains "$WORKFLOW_SKILL" "Large ad-hoc change → feature branch." "workflow sends large ad-hoc changes to a feature branch"
assert_contains "$WORKFLOW_SKILL" "Only when your human partner says \"worktree\"" "workflow keeps worktrees behind an explicit request"

assert_not_contains "$EXECUTING_SKILL" "using-git-worktrees" "executing-plans no longer requires the worktree skill"
assert_not_contains "$SDD_SKILL" "using-git-worktrees" "subagent-driven-development no longer requires the worktree skill"
assert_not_contains "$PLAN_SKILL" "using-git-worktrees" "writing-plans no longer mentions the worktree skill"
assert_not_contains "$FINISHING_SKILL" "git worktree remove" "finishing no longer cleans up worktrees"
assert_not_contains "$EXECUTING_SKILL" "chose inline execution" "executing-plans no longer waits for an inline choice"
assert_not_contains "$SDD_SKILL" "Partner chose inline" "subagent-driven-development is explicit-request only"
assert_contains "$SDD_SKILL" "explicitly asks for per-task subagent review" "subagent-driven-development names the explicit-request trigger"
assert_not_contains "$SDD_FINAL_REVIEW" "presents the options" "SDD final review no longer expects an integration menu"
assert_contains "$BOOTSTRAP" "Default Workflow" "bootstrap routes feature work to the default flow"
assert_contains "$WORKFLOW_SKILL" '`main` is read-only' "workflow keeps this fork's main read-only"
assert_contains "$FINISHING_SKILL" "Integration branch" "finishing recognizes the integration branch"
assert_contains "$REVIEW_SKILL" "ONE fix pass" "requesting-code-review matches the native one-fix-pass policy"
assert_contains "$RECEIVE_SKILL" "routine findings are ruled on and ledgered" "receiving-code-review rules routine findings in a native run"

assert_contains "$EXECUTING_SKILL" "superpowers:git-workflow" "executing-plans points at git-workflow"
assert_contains "$SDD_SKILL" "superpowers:git-workflow" "subagent-driven-development points at git-workflow"

assert_not_contains "$REPO_ROOT/README.md" "using-git-worktrees" "README no longer lists the worktree skill"

echo ""

if [ "$failures" -gt 0 ]; then
    echo "STATUS: FAILED ($failures failures)"
    exit 1
fi

echo "STATUS: PASSED"
