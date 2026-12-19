#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

args=(AgentBundle.slnx --include src --no-restore)
case "${1:-verify}" in
  format) ;;
  verify) args+=(--verify-no-changes) ;;
  *) echo "Usage: $0 [format|verify]" >&2; exit 2 ;;
esac

dotnet format style "${args[@]}" --diagnostics IDE0005 IDE0011 IDE0036 IDE0048 IDE0049 IDE0062 IDE1006
dotnet format whitespace "${args[@]}"
