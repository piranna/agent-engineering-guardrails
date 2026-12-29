# Installing for Claude Code and Codex

Two independent mechanisms exist; they combine well:

- **Skill**: loaded on demand when the agent judges the task relevant. Low context cost, not guaranteed to trigger.
- **Instructions file** (`AGENTS.md` / `CLAUDE.md`): loaded every session. Guaranteed, costs ~16 KB of context.

For rules that must always apply, use the instructions file. See the comparison in the [README](../README.md#which-method).

## Claude Code

### Skill

```bash
# Global (all projects): ~/.claude/skills/engineering-agent-guardrails
npx skills add piranna/agent-engineering-guardrails --skill engineering-agent-guardrails -a claude-code -g -y
# or
gh skill install piranna/agent-engineering-guardrails engineering-agent-guardrails --agent claude-code --scope user

# One project only: ./.claude/skills/engineering-agent-guardrails (commit it to share with your team)
npx skills add piranna/agent-engineering-guardrails --skill engineering-agent-guardrails -a claude-code -y
```

With `npx skills -g`, the files live in `~/.agents/skills/` and `~/.claude/skills/engineering-agent-guardrails` is a symlink to them.

Restart Claude Code (or start a new session) and check with `/skills` that `engineering-agent-guardrails` is listed. You can force it by asking: "use the engineering-agent-guardrails skill".

### Always-on instructions

Claude Code reads `CLAUDE.md`, not `AGENTS.md`. Keep one source of truth in `AGENTS.md` and import it:

```bash
cat dist/AGENTS.baseline.md >> AGENTS.md      # or copy the baseline from this repo
printf '@AGENTS.md\n' >> CLAUDE.md            # CLAUDE.md imports AGENTS.md
```

For every project of your user account, put the baseline in `~/.claude/CLAUDE.md` instead.

## Codex (CLI, IDE extension, app)

### Skill

```bash
# Global: ~/.agents/skills/engineering-agent-guardrails
npx skills add piranna/agent-engineering-guardrails --skill engineering-agent-guardrails -a codex -g -y
# or
gh skill install piranna/agent-engineering-guardrails engineering-agent-guardrails --agent codex --scope user

# One project only: ./.agents/skills/engineering-agent-guardrails
npx skills add piranna/agent-engineering-guardrails --skill engineering-agent-guardrails -a codex -y
```

Start a new Codex session; mention the skill by name (`$engineering-agent-guardrails`) to force it.

### Always-on instructions

Codex reads `AGENTS.md` natively, from the repository root down to the working directory, plus a global file:

```bash
# Project
cat dist/AGENTS.baseline.md >> AGENTS.md

# All projects
mkdir -p ~/.codex && cat dist/AGENTS.baseline.md >> ~/.codex/AGENTS.md
```

Codex reads instruction files up to a size limit (32 KiB by default, `project_doc_max_bytes`). The baseline is about 16 KB, so leave room for your own instructions or raise the limit in `~/.codex/config.toml`.

## Both agents in one repository

```bash
npx skills add piranna/agent-engineering-guardrails --skill engineering-agent-guardrails -a claude-code -a codex -y
```

and keep a single `AGENTS.md` with the baseline plus `CLAUDE.md` containing `@AGENTS.md`.

## Updating and removing

```bash
npx skills update            # or: gh skill update
npx skills remove engineering-agent-guardrails
```

Baseline text copied into `AGENTS.md` does not update itself: re-copy it when you upgrade. The version is in its first line.

## Local policy

Add stricter, project-specific wording after the baseline, naming each rule overridden. See [profiles/strict.md](../profiles/strict.md) and [examples/AGENTS.md](../examples/AGENTS.md).
