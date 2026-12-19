#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

dotnet tool restore
dotnet tool run agent-distribution -- build --source bundle --output artifacts/agent-distribution
