---
name: cricri
description: Plan, code, verify and deliver a task by PR or push to main, interactively or unattended after plan approval with --auto.
argument-hint: "[--auto] <task>"
disable-model-invocation: true
---

# cricri

The task is the text the user gave after the skill name.

Mode is auto when `--auto` is present, otherwise interactive.

Run the steps in order. Read each playbook file when its step starts.

1. Plan: playbook/01-plan.md
2. Code: playbook/02-code.md
3. Verify: playbook/03-verify.md
4. Break: playbook/04-break.md
5. KISS review: playbook/05-kiss-review.md
6. Unslop: playbook/06-unslop.md
7. Commit and push: playbook/07-commit-push.md
8. Retro: playbook/08-retro.md
9. Clean up: playbook/09-cleanup.md

Run steps 4 and 5 in parallel, apply their fixes together, then rerun step 3 once. Step 6 reruns step 3 only when it edits a file that the verify entry point checks.

A Small task, as the plan sizes it, skips steps 4 and 5.

## Modes

- Interactive: the human reviews the plan. Stop and ask when stuck.
- Both modes: the human always reviews and approves the plan in step 1.
- Auto: no human interaction after the plan is approved. Do not ask the user anything after step 1. Pick the simplest reasonable option for each ambiguity and list it under Assumptions. The verify loop has a budget of 5 rounds. End with a final report, written following playbook/06-unslop.md, that lists the changes, the verification summary, the pending human checks, the assumptions, the commit SHA, PR link or fallback branch, the retro PR links, and the cleanup command when the worktree remains.

## Feedback after delivery

When the human asks for a change to the same task:

- Reuse its worktree. If it is gone, create one from the PR or `cricri/<slug>` branch, or from `origin/main` when the task is already there.
- If the scope changes, update the plan and get it approved again, in both modes.
- Run steps 2, 3 and 7, then step 9. If the behavior changes in a Full task, also run steps 4 and 5. Run step 6 on any text you change.

## Hard rules

- Never skip or fake verification.
- Never force-push.
- Never push unverified code to `main`.
- Write no comments in code.
