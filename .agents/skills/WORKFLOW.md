# Workflow Overview

## Purpose

This is a high-capability, low-ceremony OpenCode workflow. Routine work stays direct; explicit spec, planning, and delegated execution workflows are reserved for work that benefits from them.

## Origins

The workflow began as an OpenCode adaptation of [obra/superpowers](https://github.com/obra/superpowers). It retains Superpowers' core progression:

```text
design -> plan -> execute -> review -> verify
```

The local version is selectively synchronized with upstream rather than installed as a complete pack. Upstream text is preserved where practical, with changes for local skill names, OpenCode agents, `.opencode/plans/`, and intentionally different workflow policy.

Last upstream sync: `obra/superpowers` `22f0b46` (v7.0.2, 2026-11-03), from previous baseline `44c9b2d`.

## Workflow Lanes

### Routine direct work

```text
user -> main agent -> implementation -> verification
```

Clear, limited requests do not require the full design and planning sequence. The main agent works directly, keeps edits within the explicit request, and runs applicable verification.

### Planned work

The user manually invokes the outer workflow when higher assurance is warranted:

```text
spec-development -> writing-plans -> execution choice
                                      |-> executing-plans
                                      `-> subagent-driven-development
```

#### 1. `spec-development`

The local name for upstream `brainstorming`. It looks before asking, asks why first, asks one question at a time, states defaults as correctable proposals, compares approaches, applies YAGNI, sizes the work (short or full spec), presents the design for approval, and writes the spec under `.opencode/plans/` covering intent, goals/non-goals/anti-goals, constraints, approaches, decisions, and what is left to the builder.

It invokes `codebase-design` for system-level module interfaces and seams.

The written spec receives independent document review. Blocking issues are fixed and re-reviewed for at most three attempts; unresolved issues then return to the user. The user reviews the final written spec before planning begins.

#### 2. `writing-plans`

Converts the approved spec into an implementation-ready plan with:

- global constraints copied exactly from the spec;
- independently testable task boundaries;
- exact files, signatures, interfaces, tests, spec values, commands, and
  expected results; code steps give signatures and pinned values, and
  implementers write bodies unless an algorithm is undetermined;
- a `**Spec:**` header and a Review Focus section naming untested,
  spec-implied failure modes, each pinned by a test in its owning task;
- exact module logic, interfaces, seams, and behavioral contracts designed with
  `codebase-design` within the approved spec constraints;
- mandatory version detection and official-documentation grounding for
  external APIs, adapted from Addy Osmani's
  [`source-driven-development`](https://github.com/addyosmani/agent-skills/tree/main/skills/source-driven-development);
- no placeholders, transcribed bodies, or undefined cross-task contracts;
- self-review (including Review Focus and plan-to-spec proportion checks)
  followed by one independent whole-plan review;
- plan-defined atomic commit boundaries placed after each group's final task,
  with included tasks, verification, staging paths, and an imperative subject.

After approval, it asks the user to review the plan and offers two execution paths, recommending one with a one-sentence reason (coupling, task count, cost of a mistake). If the user already chose a method, it asks only for plan review.

Planning owns detailed implementation design. Programmers write function
bodies but execute the completed plan without redesigning its interfaces or
contracts.

For explicit performance requirements or measured regressions, planning invokes
`performance-optimization` and embeds its benchmark and acceptance instructions
in the plan. Implementers execute those instructions rather than redesigning
the performance experiment.

#### 3a. `executing-plans`

For small, tightly coupled plans that fit comfortably in one modern model's context window. One agent critically reviews the plan, executes its tasks in order under a per-task completion contract, tracks progress, stops on ambiguity or plan deviations, and commits plan-defined groups. After the last group, a fresh `code-reviewer` on the most capable model reviews the whole range with the plan, spec, and Review Focus. Findings are re-graded by user effect; Critical/Important fixes are made once, each with a failing-first test and a green suite, in one extra review-fixes commit without re-review; minors and declined-to-judge rulings are reported. Fresh final verification follows.

#### 3b. `subagent-driven-development`

For larger plans with independently reviewable tasks. The controller sends each fresh programmer the complete current task, relevant global constraints, and only the prior interfaces it needs. It does not paste accumulated history or run parallel implementers.

Execution follows:

```text
programmer -> task spec review -> task code-quality review -> stage task
atomic boundary -> verify complete staged group -> controller commit
```

Programmers never commit. The controller owns SDD commits; the current agent owns direct-execution commits. Each task passes spec and code-quality review before staging. A commit is created only after every included task is approved and the complete staged group passes fresh verification. Review fixes remain inside the same atomic commit.

The programmer owning affected code handles review fixes. A `NEEDS_CONTEXT` report pauses review; the controller resolves it from authoritative context or asks the user, then resumes that programmer with only the answer and relevant context. A final whole-implementation review follows all tasks, receiving the plan's Review Focus; the controller rules on every declined-to-judge item.

## Inner Engineering Skills

Implementation agents selectively use focused disciplines rather than another outer workflow:

- `test-driven-development` — red-green-refactor and behavior-focused test design;
- `systematic-debugging` — root-cause investigation before fixes, using a fast
  bug-detecting feedback loop, minimized reproduction, targeted and secret-safe
  diagnostics, falsifiable hypotheses, and verified diagnostic cleanup;
- `verification-before-completion` — fresh evidence before success claims;
- `security-review` — security-sensitive changes;
- `code-architecture-wrong-abstraction` — abstraction decisions;
- `naming-cheatsheet` — naming quality.

The delegated programmer activates every matching inner skill in a fixed order:
debugging, security, abstraction, TDD, then naming. Triggers accumulate, while
unmatched skills and outer workflows remain unloaded. Completion and authorized
commits require `verification-before-completion`.

Other local utilities include `absolute-simplify`, `writing-skills`,
`using-mnemosyne-memory`, spec-and-planning `codebase-design`, planner-invoked
`performance-optimization`, and the manually invoked `handoff`, adapted from
Matt Pocock's [`handoff`](https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff).

## Intentional Divergence from Upstream Superpowers

| Area | Local workflow | Upstream Superpowers |
|---|---|---|
| Activation | User manually invokes the outer spec/plan/SDD workflow | `using-superpowers` strongly promotes automatic model invocation |
| Default lane | Direct work through `main` remains available | Skills more aggressively route work into prescribed workflows |
| Design name | `spec-development` with an intentionally narrow trigger | `brainstorming` |
| Artifact location | `.opencode/plans/` | `docs/superpowers/specs/` and `docs/superpowers/plans/` |
| Spec review | Independent document reviewer, maximum three attempts, then user escalation | Current upstream uses its own evolving review/self-review flow |
| Visual design | Visual Companion omitted | Browser-based Visual Companion is available upstream |
| Plan review | One calibrated whole-plan review | Kept close to current upstream, with local agent/path substitutions |
| Plan content | Lean steps (signatures, tests, values) plus exact Interfaces/Contract blocks, atomic commit groups, source grounding | Lean steps; no contract blocks or atomic groups |
| Execution choice | Direct execution recommended for small/tightly coupled plans, SDD for larger/independent plans, with a one-sentence reason | Offers Subagent-driven and Native with a one-sentence reason |
| Direct execution | Same-session, stop-and-ask on deviations, atomic group commits with group review, then a fresh final review; no worktree, ledger, scripts, or branch-finishing skill | Native execution with ledger rulings, `task-start`/`task-done` scripts, worktrees, and `finishing-a-development-branch` |
| SDD state | Compact inline handoffs and reports | Uses workspace scripts, briefs, reports, ledgers, and review packages |
| SDD review | Separate task-scoped spec and code-quality reviews | Current upstream combines both phases sequentially in one task reviewer |
| Commit ownership | Plans define atomic groups; execution controller verifies, stages, reviews, and commits | Upstream implementers commit individual tasks |
| Context escalation | `NEEDS_CONTEXT` goes through the controller and user, then resumes the same programmer | Upstream assumes a different subagent interaction model |
| Skill references | Local unnamespaced names; no `@` force-loading | Uses `superpowers:` names and runtime-specific references |
| Optional upstream skills | Worktrees, branch finishing, visual companion, receiving review, and parallel dispatch omitted | Included in the complete upstream collection |

## Selectively Imported Upstream Improvements

The local skills retain upstream improvements that add capability without importing the full machinery, including:

- plan task right-sizing, global constraints, explicit interfaces, placeholder checks, and self-review;
- calibrated whole-plan and spec-document review prompts;
- `writing-good-tests` guidance for observable behavior, boundaries, mocks, side effects, and mutation checks;
- robust test-polluter glob handling and explicit completion verification;
- skill-authoring guidance for matching instruction form to failure type and micro-testing wording;
- read-only, precisely scoped code-review dispatch;
- lean SDD statuses, context-efficient dispatch, and same-programmer continuation;
- plan-defined atomic commits containing individually reviewed tasks;
- v6.3-v7.0.2 imports: lean plan steps, `**Spec:**` header, Review Focus,
  step-scan and proportion self-review checks, reasoned execution
  recommendation; reviewer "spec is a vision document" and "Declined to judge"
  rules; no-subagent rules for programmers and reviewers; unreadable-evidence
  and file-by-file batched checks for spec review; executing-plans completion
  contract, fresh final review with one TDD fix pass, and rationalizations;
  full-suite TDD verification; portable debugging env checks; spec-development
  look-before-asking, why-first, stated defaults, work sizing, and anti-goals;
- deterministic delegated-programmer activation of matching inner skills;
- bug-detecting feedback-loop, reproduction-minimization, diagnostic-cleanup,
  and falsifiable-hypothesis techniques from Matt Pocock's
  [`diagnosing-bugs`](https://github.com/mattpocock/skills/tree/main/skills/engineering/diagnosing-bugs);
- Matt Pocock's standalone
  [`resolving-merge-conflicts`](https://github.com/mattpocock/skills/blob/84fdeffd12f2ee307994d1eb6feb48173b6e0502/skills/engineering/resolving-merge-conflicts/SKILL.md)
  for in-progress Git merge and rebase conflicts, imported verbatim without
  modification;
- the untrusted diagnostic-output rule from Addy Osmani's
  [`debugging-and-error-recovery`](https://github.com/addyosmani/agent-skills/tree/main/skills/debugging-and-error-recovery).
- Addy Osmani's
  [`performance-optimization`](https://github.com/addyosmani/agent-skills/tree/main/skills/performance-optimization),
  generalized beyond web applications while preserving its measurement,
  bottleneck, remeasurement, variance, correctness, and keep-or-revert workflow,
  together with a general-purpose adaptation of its
  [`performance-checklist`](https://github.com/addyosmani/agent-skills/blob/main/references/performance-checklist.md)
  for CLI, library, service, daemon, batch, database, and browser workloads.
- Matt Pocock's
  [`codebase-design`](https://github.com/mattpocock/skills/blob/84fdeffd12f2ee307994d1eb6feb48173b6e0502/skills/engineering/codebase-design/SKILL.md),
  including
  [`DEEPENING.md`](https://github.com/mattpocock/skills/blob/84fdeffd12f2ee307994d1eb6feb48173b6e0502/skills/engineering/codebase-design/DEEPENING.md)
  and
  [`DESIGN-IT-TWICE.md`](https://github.com/mattpocock/skills/blob/84fdeffd12f2ee307994d1eb6feb48173b6e0502/skills/engineering/codebase-design/DESIGN-IT-TWICE.md).
  It is used during specification for system-level design and during planning
  for exact logic, interfaces, seams, and contracts. The adaptation incorporates
  contract-first design, consistent failures, input/output separation, explicit
  side effects and idempotency, boundedness, trust-boundary validation,
  hard-to-misuse variants, and narrow Hyrum's Law awareness from Addy Osmani's
  [`api-and-interface-design`](https://github.com/addyosmani/agent-skills/blob/be42637c5af93fdc8526b68ec2f2651b930f316c/skills/api-and-interface-design/SKILL.md).
  Addy's REST/GraphQL conventions, One-Version Rule, pagination, compatibility,
  and deprecation guidance are omitted. Programmers receive and execute the
  completed design; they do not load this skill or redesign the plan.

## Change Management

Every commit that changes this workflow, its skills, or its agent integration
must include the corresponding `WORKFLOW.md` update in the same commit. Do not
commit workflow changes while this overview is stale.

## Deliberately Omitted

- the automatic `using-superpowers` bootstrap;
- the complete upstream SDD workspace/ledger/script protocol;
- mandatory worktrees and branch-finishing workflow;
- Visual Companion browser/server assets;
- `receiving-code-review` and `dispatching-parallel-agents`;
- complete Matt Pocock or Addy Osmani skill packs; only documented techniques
  and individual skills are selectively adapted.

## Pending Workflow Changes

These decisions are not yet implemented:

1. Continue evaluating narrow additions from Matt Pocock and Addy Osmani.

This document describes the workflow policy; each skill's `SKILL.md` remains authoritative for executable instructions.
