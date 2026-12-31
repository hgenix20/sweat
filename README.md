# Sweat

Drives work on a [Blood](https://blood-lang.org) package until its checks pass, within
fixed limits. Pre-alpha.

You write a plan: steps, each with a goal and a check. Sweat gives each goal to the agent
you choose, runs the check, and passes any failure back for another try. When every step
passes it asks [Tears](https://github.com/hgenix20/tears) for a seal, and works on a
refused seal the same way.

Sweat is written in Blood and works on its own: set `tears` to `[]` in the plan, and a
finished run ends as `done` instead of `sealed`. It is also the middle of "I built this
with Blood, Sweat, and Tears."

What it adds, what it costs and what is still missing: [REPORT.md](REPORT.md).

## Install

Sweat is built and tested with Blood 0.0.28 on Linux x86-64. Blood changes quickly, so use
that version:

```sh
curl -fsSL https://blood-lang.org/install.sh -o install.sh   # read it before running it
sh install.sh --version 0.0.28
./build.sh
```

## Use

```sh
./sweat run examples/alone-plan.json    # checks only, no Tears needed
./sweat run examples/plan.json          # checks only, then a real seal
./sweat run examples/clogged-plan.json  # a step that never passes
./sweat stains ../tears/demo            # the latest run on that package
```

The last three expect a built Tears checkout in `../tears`. `examples/agent-plan.json` shows
a plan with an agent.

## The plan

| Field | Meaning |
| --- | --- |
| `package` | folder of the Blood package, relative to where you run Sweat |
| `agent` | command that does the work, run in the package. `{brief}` becomes the brief, `{brief_file}` its path. `[]` means checks only |
| `tears` | command that starts Tears, run where you run Sweat. `[]` means no seal |
| `hydration` | drips allowed in the whole run, so the most times the agent can start |
| `minutes` | longest any one command may take |
| `steps` | each has an `id`, a `goal`, a `check` command, and its number of `drips` |

Commands are lists, `["blood", "test", "-k", "adds zero"]`, so arguments can contain spaces.
Every field is required.

## Names

| Name | Meaning |
| --- | --- |
| drip | one try: the agent works, then the check runs |
| hydration | the drips a run has left |
| salt | what a failed drip leaves behind: its output, given to the next drip |
| sweat stains | the record of the latest run, in `.sweat/stains.json` |

## How a run ends

| Status | Exit | Meaning |
| --- | --- | --- |
| `sealed` | 0 | every check passed and Tears sealed the package |
| `done` | 0 | every check passed; the plan names no Tears, so nothing is sealed |
| `clogged` | 1 | a step used all its drips and never passed |
| `dehydrated` | 1 | the run used up its hydration |
| `not-sealed` | 1 | the checks passed, but Tears refused or could not run |
| `broken-oath` | 1 | `tears.oath.json` changed during the run |
| `no-agent` | 1 | the agent could not be started |

Exit 2 means the plan or the command line could not be used.

## Before you run an agent

- **Sweat does not sandbox the agent.** It can do whatever the command you give it can do.
  Work in a git checkout you can throw away, or in a container.
- **Hydration limits runs, not money.** Set a spending limit in the agent itself.
- **Only the oath is protected.** An agent can still edit tests. Tears blocks tests that
  notice nothing, but read the diff before you merge it.
- `.sweat/` holds briefs and output, which can contain private paths or values. It ignores
  itself in git.

## License

MIT. See `LICENSE`.
