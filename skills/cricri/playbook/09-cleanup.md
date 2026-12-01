# Clean up

- Interactive: ask the human whether they accept the result. Auto: keep the worktree, and remove it when the human later accepts the result.
- Remove only the worktree this task created, and only when all of these are true:
  - `git status --porcelain` prints nothing.
  - The human accepted the result.
  - For a push to `main`, `HEAD` is on `origin/main`. For a PR, it is merged and its head commit is the local `HEAD`.
- Leave the worktree, run `git worktree remove <path>` without `--force`, then delete its local branch.
- Otherwise keep the worktree. Report its path, why it remains and the command that removes it.
