# Plan

Source for the grill: https://github.com/mattpocock/skills/blob/main/skills/engineering/grill-with-docs/SKILL.md

## Set up

- Create a git worktree first, so parallel runs do not collide. Use the agent's worktree tool when it has one.
- If the agent has no worktree tool, or the tool refuses because the session did not start in a git repo, run `git worktree add` inside the target repo and use absolute paths there.
- Read the target repo docs: `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, `README.md`, the CI config in `.github/workflows/`, and `Makefile`, `justfile`, `package.json` or `pyproject.toml`.
- Read the domain docs: `GLOSSARY.md`, or `GLOSSARY-MAP.md` and the glossaries it lists, and `docs/adr/`.

## Grill

Interview the human until you share one understanding of the task. Do it in both modes, before entering plan mode.

- Map the task as a design tree. Each decision branches into the decisions that depend on it.
- The frontier is every open decision whose prerequisites are settled. Ask the whole frontier in one round, then wait for the answers.
- A question that depends on another question in the same round waits for a later round.
- Number each question, give your recommended answer, and word it so "yes" accepts the recommendation:

  ```
  **Q1. <title>.** <question, with the options when there are several>

  Recommended: <answer>
  ```

- Find facts yourself. Read the code, run commands, or dispatch a sub-agent when the agent has one. Never ask the human what you can look up. Only the questions downstream of a running lookup wait for it.
- The decisions belong to the human. Put each one to them.
- When a term contradicts the glossary, say so: "The glossary defines X as A, but you seem to mean B. Which is it?"
- When a term is vague or overloaded, propose one precise term.
- Test each rule with a concrete edge case scenario that forces a precise answer.
- When the human says how something works, check the code. Surface any contradiction.
- The grill ends when the frontier is empty and the human confirms the shared understanding.
- For a Small task, ask one round at most.

## Write the domain docs

Write these files in the worktree, so they ship with the change. Create them only when the first entry exists.

- When a term resolves, add it to `GLOSSARY.md` at once. In a multi-context repo, use the glossary of the matching context. The glossary holds only project-specific terms, with no implementation details:

  ```md
  # <Context name>

  <One sentence on what this context is.>

  ## Language

  **Order**:
  A request from a **Customer** for products.
  _Avoid_: Purchase, transaction
  ```

  Pick one word per concept and list the rejected words under `_Avoid_`. Define what the term is in one or two sentences. Bold the other glossary terms.

- Write an ADR only when the decision is hard to reverse, surprising without context, and the result of a real trade-off. Most tasks need none. Name it `docs/adr/NNNN-slug.md` with the next free number:

  ```md
  # <Short title of the decision>

  <One to three sentences: the context, the decision, and why.>
  ```

## Write the plan

- Write the plan following 06-unslop.md.
- Add a Size line: Small when the change should stay under 30 lines or touches only docs and config, otherwise Full.
- Add a Decisions section with every answer from the grill that is not in the glossary or an ADR. Keep the exact values, orderings and negative requirements the human gave.
- List the glossary terms and ADRs written during the grill.
- Add a Verification section. It lists the exact commands, the end-to-end scenario that proves the change works, the tests to add or update, and the doc updates.
- In the Verification section, list as Human checks every check only the human can run, such as one that needs their login, account or device. Write "None" when there are none.
- Add a Delivery section. Choose a PR when the repo docs require one, otherwise a push to `main`.
- If the repo has no `scripts/verify.sh` or equivalent single entry point, the plan adds one and documents it in `CLAUDE.md` or `CONTRIBUTING.md`. If the repo has no CI workflow, the plan also adds one that runs the entry point on push to `main`. Skip the workflow when `origin` is not on GitHub, and say so in the plan.
- Enter plan mode, write the plan, then exit plan mode to ask for approval. Loop on feedback until the human approves. Approval counts as the request for the listed tests.
- Both modes: the human always reviews and approves the plan. Never skip this step, even with `--auto`.
