# AgentBundle

[![verify](https://github.com/mackysoft/agent-bundle/actions/workflows/verify.yaml/badge.svg)](https://github.com/mackysoft/agent-bundle/actions/workflows/verify.yaml) [![NuGet](https://img.shields.io/nuget/v/MackySoft.AgentBundle?label=MackySoft.AgentBundle)](https://www.nuget.org/packages/MackySoft.AgentBundle) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/mackysoft/agent-bundle/blob/master/LICENSE)

AgentBundle installs Japanese-language skills for Codex, Claude Code and GitHub Copilot. Choose individual skills or a category. Git skills include shell helpers for preserving existing changes and checking the destination of a push.

**Upgrading from 8.x?** Read [Migration from 8.x](#migration-from-8x) before replacing the CLI if you want to remove custom agents.

## Install

Use the .NET 10 SDK. Git helpers also need Git and a POSIX shell. Pull request operations use GitHub CLI.

```sh
dotnet tool install --global MackySoft.AgentBundle
agent-bundle skills list --pretty
agent-bundle skills install --host codex --scope user --skill game-design --dry-run --print-diff
agent-bundle skills install --host codex --scope user --skill game-design
```

For project installations, specify the repository root. The JSON report shows the target directory, dependencies and any reload instructions.

```sh
agent-bundle skills install --host claude-code --scope project --repository-root . --category docs
agent-bundle skills install --host github-copilot --scope project --repository-root . --category development,git
```

## Skills

| Category | Included skills |
| --- | --- |
| `development` | `software-design`, `code-authoring-rules`, `csharp-authoring-rules`, `unity-authoring-rules` |
| `docs` | `writing`, `changelog` |
| `game` | `game-planning`, `game-design`, `game-interface-design`, `game-balance-analysis`, `gameplay-observation` |
| `git` | `branch-create`, `commit`, `sync-latest`, `push`, `pr-submit`, `pr-merge` |

Use `--skill` to select by name or `--category` to select a group. Comma-separated values select multiple entries. Check `agent-bundle skills list --pretty` for descriptions and dependencies.

## Update and remove

Updating the .NET tool replaces the CLI and its embedded catalog. Run `skills update` separately for each host and scope. It also installs missing skills matching your selection. Reuse the original `--repository-root` or `--target-dir` if applicable. Review any local edits before replacing files.

```sh
dotnet tool update --global MackySoft.AgentBundle
agent-bundle skills update --host codex --scope user --category game,docs --dry-run --print-diff
agent-bundle skills update --host codex --scope user --category game,docs
agent-bundle skills doctor --host codex --scope user --category game,docs
```

Use `skills uninstall` for a current skill, `skills prune` for a retired skill, and `skills export` for a separate copy. See `agent-bundle skills <command> --help` for options.

## Migration from 8.x

Version 9 ships 17 skills and removes the ten custom agents and the `agents` command. Existing files stay in place until you change them.

1. To remove previously managed agents, run **8.0.9** with the original host, scope and any target overrides. Replace `architect` with the installed names. Review the preview, then repeat without `--dry-run`. If you already upgraded, install 8.0.9 in an isolated directory with `dotnet tool install --tool-path ./legacy-tools MackySoft.AgentBundle --version 8.0.9` and use `./legacy-tools/agent-bundle` for this step.

   ```sh
   agent-bundle agents uninstall --host codex --scope user --agent architect --dry-run
   ```

2. Update the tool and the skills you want to keep. The five game skills moved from `game-planning` to `game`. `writing` and `changelog` moved to `docs`. Skill names are unchanged.
3. Review [the 8.0.9 catalog](https://github.com/mackysoft/agent-bundle/tree/8.0.9/bundle/skills) for retired skills, including old dependencies. Preview removal by name and repeat without `--dry-run` only for the files you want to remove.

   ```sh
   agent-bundle skills prune --host codex --scope user --skill challenge --dry-run
   ```

## Development

Edit `bundle/skills/<category>/<name>/`. [Agent Distribution](https://github.com/mackysoft/agent-distribution) generates the packaged catalog and manages installed files. With the .NET 10 SDK, .NET 8 runtime for the generator, Bash, Git and jq installed, run `bash scripts/verify.sh` to build the tool and test it in temporary projects.
