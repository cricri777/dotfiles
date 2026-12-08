# Commit and push

- Stage only the files this task changed.
- Write the commit message following 06-unslop.md, and end it with the session's attribution line when the agent gives one.
- Run `git fetch origin && git rebase origin/main`. If the task is already on a pushed PR or `cricri/<slug>` branch, run `git merge origin/main` instead, because a rebase would need a force push. Resolve merge conflicts with the same rules, using `git commit` to finish or `git merge --abort` to stop.
- If the rebase stops on a conflict, resolve it:
  - Read both sides and the commits that touched the file (`git log origin/main -- <file>`).
  - Keep the intent of both sides. Never drop a change from `main` to make yours fit.
  - Remove every conflict marker, `git add` the file, `git rebase --continue`.
  - If the intent of a side is unclear, interactive mode stops and asks. Auto mode runs `git rebase --abort` and uses the fallback.
- If the rebase or merge brought new commits, rerun 03-verify.md.
- Deliver as the plan's Delivery section says.
  - Push to `main`: run `git push origin HEAD:main`.
  - PR: push to the task branch, named as the repo docs ask or `cricri/<slug>`. Open the PR the first time, following the repo's template and 06-unslop.md. When `origin` is not on GitHub, report the branch instead. Never merge the PR.
  - Auto with pending Human checks: never push to `main`. For a push to `main`, push `HEAD:cricri/<slug>` instead. For a PR, start its body with an "Unverified" section that lists the checks. When the human reports that they pass, use the push to `main` above or remove that section.
- If the push is rejected because `main` moved, fetch, rebase, resolve and verify again. After 3 rejections, interactive mode stops and asks. Auto mode uses the fallback.
- If the repo has CI, wait for the triggered run without printing its progress: `gh run watch <run-id> --exit-status > /dev/null`, or `gh pr checks --watch > /dev/null` for a PR. If it is red, read only `gh run view <run-id> --log-failed | tail -50`, then fix forward through 03-verify.md. On `main`, you can instead run `git revert`, push, and report.
- Never force-push.
- Fallback: push `HEAD:cricri/<slug>`, leave `main` untouched, and explain in the report. Auto mode uses this when verification still fails after the budget.
