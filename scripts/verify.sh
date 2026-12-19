#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

dotnet restore AgentBundle.slnx
bash scripts/code-quality.sh verify
bash scripts/pack.sh 0.0.0
dotnet tool run agent-distribution -- build --source bundle --output artifacts/agent-distribution --check
sh scripts/test-git-skill-helpers.sh
