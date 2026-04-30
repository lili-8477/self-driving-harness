# <PROJECT_NAME>

Single source of truth: `progress.md`.

Run `/tick` to advance one step. The Stop hook re-prompts `/tick` automatically until either:
- `## Status: complete` is written to `progress.md`, or
- `~/.claude/.tick_paused` exists.

## Quick reference

| Goal | Command |
|---|---|
| Run one step | `/tick` |
| Pause the loop | `touch ~/.claude/.tick_paused` |
| Resume | `rm ~/.claude/.tick_paused` |
| Hard stop | append `## Status: complete` to `progress.md` |
| Audit trail | `git log progress.md` and `cat .audit.log` |
| Job history (SLURM) | `cat .jobs.log` |

## Layout

- `progress.md` — the only state. Subagents read it; planner / executor / reviewer write specific sections.
- `pipelines/` — canonical plan templates the planner copies from. One file per pipeline variant.
- `.claude/commands/tick.md` — orchestrator (router) prompt.
- `.claude/agents/{planner,executor,reviewer}.md` — subagents with narrow tool allowlists.
- `.claude/skills/<domain>-<verb>/SKILL.md` — verb library for repeated operations (optional).
- `.claude/hooks/*.sh` — audit log, auto-commit, jobid capture, stop re-prompt.
- `scripts/<step_id>/` — generated scripts + (gitignored) mirrored artifacts.
- `results/` and `figures/` — small mirrored outputs (large files stay on the compute backend).

## Router priority (the pure function)

1. `## Plan` empty → planner
2. ☐ in `## Review feedback` → executor (handle feedback first)
3. ☑ in plan without `(reviewed)` → reviewer
4. ☐ in plan → executor
5. all reviewed → write `## Status: complete` and stop

## Project-specific configuration

Fill these in once when bringing up a new project:

- **Compute backend**: <local | SLURM cluster <name> | k8s | other>
- **Project root**: <absolute path on compute backend, if remote>
- **Conda/venv**: <env name> at <path/to/conda.sh>
- **Input data layout**: <where inputs live, what files are expected>
- **Permission allowlist**: edit `.claude/settings.json` to allow the specific cluster hostname / shell commands needed.

## Spec

Document design intent in `docs/specs/<date>-<pipeline>-design.md`. Update the spec, then update the implementation — not the other way around.
