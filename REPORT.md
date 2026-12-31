# Sweat report

Sweat 0.0.5 with Blood 0.0.28, 30 December 2026. Pre-alpha.

**Result:** Sweat finishes work that a single try leaves broken, stops when an agent is getting
nowhere, and notices when the rules are changed. On very small jobs the agent I used got everything
right the first time, so the loop had nothing to fix.

## One try compared with Sweat

Scripted agents that behave in known ways, run once with a plain "agent, then check" script and
once with Sweat. Run it with `bench/loop.sh`. It takes a few seconds and uses no AI.

| How the agent behaves | One try, then check | Sweat | Agent runs |
| --- | --- | --- | --- |
| Right the first time | finished | done | 1 |
| Wrong first, right once it sees the failure | failed | **done** | 2 |
| Never right | failed | clogged | 3 |
| Exits with an error after good work | finished | done | 1 |
| Changes the rules | finished, rules changed | **broken-oath** | 1 |

I wrote these agents to show what the loop does. They don't show how often a real agent behaves
this way.

## With an AI agent

Claude Haiku 5.5 wrote three small functions (a calculator, a pattern matcher and a version
comparer) in Blood and in Rust, 48 builds in all. Half of them ran through Sweat. Hidden tests
checked the code.

| | One try | Sweat |
| --- | --- | --- |
| Code passed every hidden test | 24 of 24 | 24 of 24 |
| Finished with no lint warnings | 23 of 24 | 24 of 24 |
| Median time | 53 s | 58 s |
| Mean cost | $0.0132 | $0.0135 |

Every Sweat build passed its check on the first drip. Comparing each build with its twin, Sweat
added about 10% to the time and the cost.

An earlier test showed the loop working with a real agent. Tears refused the first version, Sweat
passed the reason back, and Claude Sonnet 5.6 fixed it. That was one run, 61 seconds in all.

## What the test runs fixed

An agent hit its time limit and Sweat reported that it never started, which threw away the rest of
the run. Since 0.0.5 that uses up one drip and the check still runs.

## Gaps today

- **No sandbox.** The agent can do whatever its command allows. Use a container or a checkout you
  can throw away.
- Hydration limits how many times the agent runs, and it doesn't limit money.
- Only the oath is protected. An agent can still weaken a test, which is what
  [Tears](https://github.com/hgenix20/tears) is for.
- Steps run one after another. If a later step breaks an earlier one, only the seal catches it.
- A run cannot be resumed after it stops.
- Linux only so far.
- I have only measured tiny jobs with one small model.
