# Verify

This step blocks everything after it.

- Run the repo verify entry point. If none exists, run every check found in the docs and CI: build, lint, format, typecheck and the full test suite.
- Run the plan's end-to-end scenario on the real thing. Use the `run` skill for apps when the agent has one, and a real CLI invocation for scripts.
- Re-read the full diff on the first round, then only the hunks changed since. Check correctness, edge cases, clarity, debug leftovers and comments.
- On failure, fix and rerun from the top.
- Send long output to a log file and show only the exit code and the failures or the last 40 lines, such as `cmd > /tmp/verify.log 2>&1; echo $?; tail -40 /tmp/verify.log`.
- Quote real command output, never a summary of what you expect.
- If you find another check only the human can run, add it to the Human checks.
- Interactive: ask the human to run the Human checks and wait for the results. If anything else cannot be verified, stop and ask.
- Auto: leave the Human checks pending and run every other check. 07-commit-push.md delivers pending checks outside `main`.
- Auto: after 5 failed rounds, go to the fallback in 07-commit-push.md.
