---
name: executing-plans
description: Use when executing a written, small-scope implementation plan directly without subagents
---

# Executing Plans

## Overview

Load plan, review critically, execute all tasks, report when complete.

Use this for plans that fit comfortably in the current context and benefit from one agent retaining the whole implementation. Use `subagent-driven-development` for larger plans with independently reviewable tasks or when fresh context per task is valuable.

**Announce at start:** "I'm using the executing-plans skill to implement this plan."

## The Process

### Step 1: Load and Review Plan

1. Read plan file
2. Review critically - identify any questions or concerns about the plan
3. If concerns: Raise them with your human partner before starting
4. If no concerns: Create todos for the plan items and proceed

### Step 2: Execute Tasks

For each task:
1. Mark as in_progress
2. Follow each step exactly, in its RED-GREEN order
3. Run verifications as specified and compare each `Expected:` line against real output
4. Confirm the completion contract below, then mark as completed
5. If this closes an atomic commit group, follow Step 3 before continuing

**Completion contract.** Before marking a task complete, all of the following
are true, with evidence in this session — not inferred from the diff looking
right:

- Every test the task names exists and ran in this task, and you read the output.
- The final test run for the task passed.
- Every `Expected:` line was compared against real output.
- No deviation from the plan was made silently: any contradiction with the
  spec, mismatched interface, or command that cannot work stopped execution
  and was resolved with your human partner.

**REQUIRED SUB-SKILL:** `verification-before-completion` governs the claim.
If any item is missing, the task is not complete: finish it.

### Step 3: Commit an Atomic Group

The current executing agent owns direct-execution commits. At each boundary
defined by the plan, choosing Direct Execution explicitly authorizes these
plan-defined local commits, but not pushes or other externally visible actions:

1. Confirm every included task is complete and run the group's fresh verification.
2. Review the complete group diff and stage only the plan's listed paths.
3. Inspect status and the staged diff for unrelated changes and secrets.
4. Use `requesting-code-review` to review the complete staged group.
5. Fix all blocking findings, rerun group verification, re-stage only planned
   paths, and resume the same reviewer until approved.
6. Re-inspect status and the final staged diff, then commit using the plan's subject.

Never commit a partial group, split one task across commits, include unrelated
changes, or leave fixes for a later commit. If verification or review fails,
do not commit.

### Step 4: Final Review

After the last commit group, dispatch a fresh `code-reviewer` subagent with
`requesting-code-review/code-reviewer.md` on the most capable available model,
specified explicitly (an omitted model inherits the session's). Review the
complete range from the merge-base (e.g. `git merge-base main HEAD`) to `HEAD`,
giving it the plan and spec paths and the plan's Review Focus section verbatim
if it has one. Do not skip it or replace it with your own read of the diff.

Sort the findings before acting on any of them. Severity labels are advice;
re-grade each finding by its effect: what a reasonable person using this
software gets if it ships, not whether the spec names the trigger. Then:

- **Critical and Important** enter the fix pass.
- **Minor** findings are deferred and listed in your final message under
  "Deferred minors". They never enter the fix pass.
- **Declined to Judge:** rule on every line — treat it as a finding, or list
  it in your final message with why it stands and what it costs if wrong.

Fix Critical and Important findings yourself in ONE pass. Verify each by TDD,
not by re-review: write the test that reproduces the finding, watch it fail,
make it pass, then run the whole suite. Stage only the fix paths, inspect the
staged diff for unrelated changes and secrets, and create one extra commit
whose subject describes the review fixes. Do not dispatch a re-review.

A finding you decide not to fix is reported in your final message with why
the code stands and what it costs if wrong. There is no second fix pass.

### Step 5: Complete Development

After the final review and its fixes:
- **REQUIRED SUB-SKILL:** Use `verification-before-completion`
- Run the fresh, complete verification required by the plan and repository
- Check the implementation against the plan before reporting completion
- Report deferred minors and every ruling on findings or declined items

## When to Stop and Ask for Help

**STOP executing immediately when:**
- Hit a blocker (missing dependency, test fails, instruction unclear)
- Plan has critical gaps preventing starting
- You don't understand an instruction
- Verification fails repeatedly

**Ask for clarification rather than guessing.**

## When to Revisit Earlier Steps

**Return to Review (Step 1) when:**
- Partner updates the plan based on your feedback
- Fundamental approach needs rethinking

**Don't force through blockers** - stop and ask.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "I remember what Task N says" | You remember a summary. The plan has the exact values. Read it. |
| "The plan's code is right, skip watching the test fail" | A test you never saw fail proves nothing. It is one step. Run it. |
| "I'll run the full suite at the end instead of per step" | Per-step runs are how you learn which step broke it. The end-of-task run is the contract, not a substitute. |
| "The plan is wrong here, I'll just do the right thing" | Stop and ask. Unannounced deviation is a decision made in secret. |
| "I read my own diff carefully; the final reviewer is redundant" | Same author, same blind spots. The reviewer is the only fresh context this run buys. |
| "Tests should pass, the change was trivial" | "Should" is not evidence. The contract requires the command and its output. |
| "The reviewer said Minor, so it's Minor" | The label may have graded the spec's silence. Grade what the person gets. Re-grade, then gate. |
| "The fix is obvious, no need for a failing test first" | The failing test is the only proof the finding was real and is now gone. |
| "I'll fix the minors too while I'm in there" | Every minor you fix is work your partner did not ask for. Report them; your partner decides. |

## Remember

- Review plan critically first
- Follow plan steps exactly
- Don't skip verifications
- Reference skills when plan says to
- Stop when blocked, don't guess
- Never start implementation on main/master branch without explicit user consent
