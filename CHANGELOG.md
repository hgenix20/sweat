# Changelog

## 0.0.5

- An agent that runs out of time uses up its drip, and the check still runs. It used to end
  the run as `no-agent`, even when the work was finished.

## 0.0.4

- After a refused seal, the brief no longer tells the agent to run Tears. Sweat runs it when
  the agent stops, so the agent does not need permission to. The brief lists the checks that
  must still pass.
- The brief mentions `tears.oath.json` only when the package has one.
- New `examples/alone-plan.json`, which runs without Tears.

## 0.0.3

- The loop is real. `agent` names a command that does the work. Each failed check goes back
  to it, along with what Tears remembers, until the step passes or the limits run out. A
  refused seal is worked on the same way.
- `hydration` limits agent runs across the whole run, and `minutes` limits each command.
- The run stops if the agent changes `tears.oath.json`.
- A seal counts only if the vial says so. Any command that exited 0 used to be enough.
- Tears is optional. Without it a finished run is `done`, never `sealed`.
- An empty plan is refused. It used to be sealed.
- Commands are lists, so arguments can contain spaces.
- `sweat stains` shows the latest run. It replaces `sweat-run.json`.
- New names. Plans from 0.0.2 are rejected.
  - `reps` is now `drips`, and `stamina` is now `hydration`
  - `obligation` is now `goal`, and `verify` is now `check`
  - status `off-track` is now `clogged`, and `spent` is now `dehydrated`

## 0.0.2

- Calls `tears seal`, so it needs Tears 0.0.10 or later.
- Renamed to fit the theme. Plans using the old names are rejected.
  - `max_attempts` is now `reps`
  - `budget.max_total_steps` is now `stamina`
  - status `budget-exhausted` is now `spent`
  - `gate_passed` in `sweat-run.json` is now `sealed`
