# Engineering Agent Guardrails

A small, versioned set of engineering instructions for coding agents: how to test, debug, report evidence, keep changes safe and work efficiently. This is a draft, not a claim of conformance to an external standard.

The rules are plain Markdown with stable identifiers (`EAG-TEST-001`, `EAG-CHANGE-009`, ...). No runtime, CLI or preprocessor is required.

## What's in the box

| Module | Rules | Covers |
| --- | --- | --- |
| [Testing](rules/testing.md) | `EAG-TEST-*` | Not weakening tests or gates, focused vs. full validation, coverage |
| [Debugging](rules/debugging.md) | `EAG-DEBUG-*` | Reproduce first, reuse existing mechanisms, fix causes not symptoms |
| [Evidence](rules/evidence.md) | `EAG-EVIDENCE-*` | Never claim a state (tested, pushed, ready) without observed evidence |
| [Change safety](rules/change-safety.md) | `EAG-CHANGE-*` | Scope, approval boundaries, contradictions, recovery, debt |
| [Work cycle](rules/work-cycle.md) | `EAG-CYCLE-*` | Batching, ETAs, delegation, non-interactive git commands |

Each module is independently adoptable. Some rules cross-reference rules in other modules (for example `EAG-CHANGE-005` cites `EAG-CYCLE-001`), so adopt the whole set unless you have a reason not to.

## Installation

Pick one. All of them put the same content in front of your agent; they differ in how binding it is (see [Which method?](#which-method)).

### 1. As an agent skill with `npx skills`

Works with Claude Code, Codex, Cursor, Gemini CLI, Copilot, OpenCode and many other agents supported by [`skills`](https://github.com/vercel-labs/skills).

```bash
# Into the current project (./.claude/skills/, ./.agents/skills/, ...)
npx skills add piranna/agent-engineering-guardrails

# Globally, for a specific agent, non-interactively
npx skills add piranna/agent-engineering-guardrails --skill engineering-agent-guardrails -a claude-code -g -y
```

Update with `npx skills update`, remove with `npx skills remove engineering-agent-guardrails`.

### 2. As an agent skill with the GitHub CLI

Requires GitHub CLI with the `gh skill` command (preview).

```bash
# Into the current project
gh skill install piranna/agent-engineering-guardrails engineering-agent-guardrails --agent claude-code

# For your user account, available in every project
gh skill install piranna/agent-engineering-guardrails engineering-agent-guardrails --agent claude-code --scope user

# Pin a released version
gh skill install piranna/agent-engineering-guardrails engineering-agent-guardrails@v0.15 --agent claude-code
```

Update with `gh skill update`. Pinning with `@<tag>` needs a git tag or release with that name; none exist until the maintainer publishes one (`gh skill install` of the default branch works regardless).

### 3. Manual installation

**a) Self-contained baseline (most binding, no skill support needed).** Copy [dist/AGENTS.baseline.md](dist/AGENTS.baseline.md) into your project's `AGENTS.md` (or `CLAUDE.md`, `.github/copilot-instructions.md`, `.cursor/rules/`, ...), or append it:

```bash
curl -fsSL https://raw.githubusercontent.com/piranna/agent-engineering-guardrails/main/dist/AGENTS.baseline.md >> AGENTS.md
```

**b) Local references.** Copy `rules/` to `docs/guardrails/rules/` in your repository and point `AGENTS.md` at the files, as in [examples/AGENTS.md](examples/AGENTS.md).

**c) Skill, by hand.** Copy the folder [skills/engineering-agent-guardrails](skills/engineering-agent-guardrails) to the skills directory your agent reads, for example:

| Agent | Project | User |
| --- | --- | --- |
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Codex, Gemini CLI, Cursor, OpenCode, GitHub Copilot (project), others | `.agents/skills/` | `~/.agents/skills/` (Copilot: `~/.copilot/skills/`) |

These locations can differ between agent versions; check your agent's documentation, or let `gh skill install`/`npx skills add` choose the right one.

Step-by-step instructions for **Claude Code** and **Codex** (skill, `CLAUDE.md`/`AGENTS.md`, global and per-project): [docs/INSTALL.md](docs/INSTALL.md).

### Which method?

| | Skill (1, 2, 3c) | Baseline in `AGENTS.md` (3a) | Local references (3b) |
| --- | --- | --- | --- |
| Loaded | On demand, when the agent judges the task relevant | Always | Only if the agent follows the links |
| Reliability | Depends on the agent's skill triggering | Highest | Medium |
| Context cost | Low | ~16 KB every session | Low |
| Updates | `npx skills update` / `gh skill update` | Re-copy manually | Re-copy manually |

If you need the rules to apply to every change, use the baseline. A skill may simply not be activated for a given task, and a remote link alone does not guarantee that an agent retrieves anything.

## Configuring stricter policy

Record project-specific choices (approval requirements, coverage targets, real gate commands) in your `AGENTS.md`, naming the rule being overridden. See [profiles/strict.md](profiles/strict.md) for example wording and [examples/AGENTS.md](examples/AGENTS.md) for a complete file. These are templates to copy, not configuration that is imported automatically.

## Repository layout

```
rules/                 Canonical rule modules (source of truth)
dist/AGENTS.baseline.md  Self-contained snapshot of all rules, one bullet per rule
skills/engineering-agent-guardrails/
  SKILL.md             Skill entry point
  references/          Copies of rules/ (generated, do not edit)
profiles/ examples/    Example local policy and AGENTS.md
docs/INSTALL.md        Claude Code and Codex installation guide
scripts/               Maintenance scripts
SPEC.md                Adoption, precedence and normative terms
```

## Maintaining

- Edit only `rules/*.md` (and update `dist/AGENTS.baseline.md` by hand to match, it is a manually maintained condensed snapshot).
- Run `scripts/sync-skill.sh` to refresh the skill's `references/`. `scripts/check.sh` (also run in CI) verifies that references match `rules/`, that rule IDs match the baseline, and that one version is used everywhere.
- Validate the skill with `gh skill publish --dry-run`.
- Release: bump the version in `README.md`, `SPEC.md`, `dist/AGENTS.baseline.md` and `skills/*/SKILL.md`, run `scripts/check.sh`, then tag and release with `gh skill publish --tag vX.Y`.

## Status

Draft 0.16. Rule identifiers are stable; a moved rule gets a new ID and the old one is listed as retired in [SPEC.md](SPEC.md#identifier-changes); wording and policy choices need review against real projects before a 1.0 release. The distribution file is a manually maintained snapshot of the baseline; update it whenever normative rules change. Licensed under [CC0 1.0](LICENSE).
