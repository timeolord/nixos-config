# .github, ci for this repo

One job: keep `../TODO.md` and the github issues in step. Nothing here touches the systems.

- `workflows/todo-sync.yml` runs `scripts/todo_sync.py` on pushes to main that change `TODO.md`, on issue events, and by hand from the actions tab. runs are queued one at a time.
- push runs: `TODO.md` wins. unnumbered open lines become issues and get their number written back, titles and ticks are copied to the issues, lines removed since the previous push close their issue, and open issues never listed get added.
- issue runs: that issue wins. opening, editing, closing, reopening or deleting it updates or adds its line.
- the bot commits with one sentence messages. changes it makes with the workflow token do not trigger it again, so there is no loop.
- the bot commits land on main, so `rb` picks them up on its `git pull`. `rb` pulls fast forward only, so if a local edit and an issue run diverge, `rb` stops instead of merging; reconcile by hand (rebase onto origin/main, or reset to it) then rerun. the same stop protects a force pushed history rewrite from being merged back.

## check

`python3 -I .github/scripts/test_todo_sync.py`, then watch a run with `gh run list --workflow todo-sync.yml`.
