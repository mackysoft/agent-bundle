#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

version="${1:?Usage: bash scripts/pack.sh <version>}"
bash scripts/generate-bundle.sh
dotnet pack src/AgentBundle/AgentBundle.csproj -c Release -p:Version="$version" --output artifacts/packages
bash scripts/verify-cli-package.sh artifacts/packages "$version"
