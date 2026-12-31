#!/usr/bin/env bash
# Check, lint, test, and build the Sweat steering loop.
set -euo pipefail
cd "$(dirname "$0")/src"
blood check
blood lint
blood test
blood build sweat.main -o ../sweat
echo "Built ./sweat. Try: ./sweat run examples/alone-plan.json"
