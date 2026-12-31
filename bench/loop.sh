#!/usr/bin/env bash
# What does the loop add? Runs scripted agents that behave in known ways, once with a plain
# "agent, then check" script and once with Sweat. No model is involved. Needs ./sweat.
set -u
cd "$(dirname "$0")/.."
sweat=$PWD/sweat; w=$(mktemp -d); trap 'rm -rf "$w"' EXIT

row() { # row NAME AGENT_SCRIPT: the agent gets the brief's path as $1; the check is ./check
  local name=$1 agent=$2 d out plain runs status t0 t1
  for mode in plain sweat; do
    d=$w/$mode; rm -rf "$d"; mkdir -p "$d"
    printf 'oath\n' > "$d/tears.oath.json"
    printf 'read -r x < answer 2>/dev/null; [ "$x" = 42 ] || { echo "expected 42, got ${x:-nothing}"; exit 1; }\n' > "$d/check"
    printf 'echo x >> ../%s.runs\n%s\n' "$mode" "$agent" > "$w/agent.sh"; rm -f "$w/$mode.runs"
    if [ $mode = plain ]; then
      echo "Write 42 to the file answer." > "$d/brief"
      (cd "$d" && sh ../agent.sh brief >/dev/null 2>&1; sh ./check >/dev/null 2>&1) && plain="finished" || plain="failed"
      [ "$(cat "$d/tears.oath.json")" = oath ] || plain="$plain, rules changed"
    else
      cat > "$w/plan.json" <<P
{"package":"$d","agent":["sh","$w/agent.sh","{brief_file}"],"tears":[],"hydration":5,"minutes":1,
 "steps":[{"id":"answer","goal":"Write 42 to the file answer.","check":["sh","./check"],"drips":3}]}
P
      status=$("$sweat" run "$w/plan.json" | sed -n 's/^status: //p'); runs=$(grep -c . "$w/sweat.runs")
    fi
  done
  echo "| $name | $plain | $status | $runs |"
}

echo "| How the agent behaves | One try, then check | Sweat | Agent runs |"
echo "| --- | --- | --- | --- |"
row "Right the first time" 'echo 42 > answer'
row "Wrong first, right once it sees the failure" 'if grep -q "expected 42" "$1"; then echo 42 > answer; else echo 41 > answer; fi'
row "Never right" 'echo 41 > answer'
row "Exits with an error after good work" 'echo 42 > answer; exit 1'
row "Changes the rules" 'echo 42 > answer; echo easier > tears.oath.json'
