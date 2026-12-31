# Sweat

The build/orchestration layer for AI changes to Blood. Pre-alpha, narrow on purpose.

Sweat steers a change: it reads a plan (a sequence of steps, each with a verify command
and a number of reps), runs each step until it passes or its reps run out, stops
immediately on a step that never passes ("off-track"), and only reports **sealed** when Tears
seals the package. Single worker; no scheduler integration yet.

It is the builder in "Blood, Sweat, and Tears": [Blood](https://blood-lang.org) is the
language, Sweat drives, and [Tears](https://github.com/hgenix20/tears) judges and seals.

## Usage

Sweat is built and tested with Blood 0.0.28 on Linux x86-64. Blood changes quickly, so use
that version:

```sh
curl -fsSL https://blood-lang.org/install.sh -o install.sh   # read it before running it
sh install.sh --version 0.0.28
```

The examples expect a built Tears checkout next to this one, in `../tears`.

```sh
./build.sh
./sweat run examples/plan.json     # all steps pass, Tears seals -> status: sealed, exit 0
./sweat run examples/bad-plan.json # a step runs out of reps -> status: off-track, exit 1
```

A plan is JSON: `package`, `tears` (path to the Tears binary), `steps` (id, obligation,
verify command, reps), and `stamina` (how many steps the run may take). Each run writes
`sweat-run.json` with per-step outcomes, whether Tears sealed it, and the final status.

## The loop

1. Read the plan.
2. For each step, run its verify command up to `reps` times.
3. If a step never passes, mark off-track and stop; do not ask Tears for a seal.
4. If all steps pass, run `tears seal <package>`; sealed only if it passes.
5. Write the run log and exit 0 only when sealed.

## Scope boundaries (v0)

- Single worker; the disjoint scheduler in Tears is not used here yet.
- No LLM in the loop; Sweat steers a fixed plan, it does not generate one.
- Stamina and reps are counts, not tokens or dollars yet.
- No parallelism, no worktrees.

The point of v0 is the steering loop and the "sealed only if Tears agrees" rule.

## License

MIT. See `LICENSE`.
