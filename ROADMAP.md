# Roadmap

## Faster cricri verification

A task can run the full verification five times: step 3, after Break, after the KISS review, after the rebase and in the guard hook.

- [ ] Run Break and the KISS review in parallel on the same diff.
- [ ] Give Break its own copy of the code, so its tests don't disturb the review.
- [ ] Verify once after applying both sets of fixes and unslop.
- [ ] Rerun Break on the fix when it finds a bug.

## One feature process for cricri and add-feature

Flurry's `add-feature` skill repeats most of the cricri steps, so start this after [#22](https://github.com/cricri777/dotfiles/pull/22) is merged.

- [ ] Let cricri own the process.
- [ ] Reduce `add-feature` to the rules specific to flurry.
- [ ] Make cricri read those rules in step 1.
