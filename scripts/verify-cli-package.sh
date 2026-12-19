#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

packages="${1:?Expected directory containing the NuGet package}"
version="${2:?Expected package version}"
test -f "$packages/MackySoft.AgentBundle.$version.nupkg"
sandbox=$(mktemp -d "$PWD/artifacts/smoke.XXXXXXXX")
trap '[[ "$sandbox" == "$PWD"/artifacts/smoke.???????? ]] && rm -rf -- "$sandbox"' EXIT
dotnet tool install --tool-path "$sandbox/tool" --source "$packages" MackySoft.AgentBundle --version "$version"
cli="$sandbox/tool/agent-bundle"
[[ "$("$cli" --version | tr -d '\r')" == "$version" ]]
if "$cli" agents list >/dev/null 2>&1; then
  echo "The retired agents command reported success" >&2
  exit 1
fi

# Compare the installed CLI's public catalog with the skills selected for distribution.
expected=$(for skill in bundle/skills/*/*/skill.json; do basename "$(dirname "$skill")"; done | LC_ALL=C sort)
catalog=$("$cli" skills list)
jq -e --argjson version "$(jq .bundleVersion bundle/bundle.json)" \
  '.Payload.Skills | length > 0 and all(.SkillBundleVersion == $version)' <<< "$catalog" >/dev/null
diff -u <(echo "$expected") <(echo "$catalog" | jq -r '.Payload.Skills[].SkillName' | tr -d '\r' | LC_ALL=C sort)
categories=$(echo "$catalog" | jq -r '.Payload.Categories | join(",")' | tr -d '\r')

for host in codex claude-code github-copilot; do
  project="$sandbox/$host"
  mkdir "$project"
  args=(--host "$host" --scope project --repository-root "$project" --category "$categories")
  "$cli" skills install "${args[@]}" --dry-run | jq -e '.Status == "ok" and .Payload.DryRun' >/dev/null
  test -z "$(ls -A "$project")"
  "$cli" skills install "${args[@]}" | jq -e '.Status == "ok"' >/dev/null
  diff -u <(echo "$expected") <(find "$project" -name SKILL.md | awk -F/ '{print $(NF-1)}' | LC_ALL=C sort)
  for command in update doctor uninstall; do
    "$cli" skills "$command" "${args[@]}" | jq -e '.Status == "ok"' >/dev/null
  done
  test -z "$(find "$project" -name SKILL.md -print -quit)"
  echo "Verified skill lifecycle for $host"
done
