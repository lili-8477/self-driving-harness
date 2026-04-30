# Tick harness — generic template

A self-driving Claude Code project skeleton. The orchestrator is a 5-rule pure
function over a single state file (`progress.md`); subagents do the work; hooks
glue the loop together so it runs unattended until either every step is reviewed
or a blocker is logged.

## Layout

```
.claude/
  commands/tick.md         # orchestrator prompt (the router)
  agents/
    planner.md             # one-shot: plan + gates + decisions
    executor.md            # runs one step end-to-end
    reviewer.md            # re-runs gates from a clean context
  hooks/
    stop_tick.sh           # re-prompts /tick after every assistant turn
    posttool_commit.sh     # auto-commits progress.md changes
    posttool_jobid.sh      # captures sbatch jobids → .jobs.log
    pretool_audit.sh       # appends every tool call → .audit.log
  settings.json            # tool permission allowlist + hook bindings
pipelines/
  _TEMPLATE.md             # blueprint for a new pipeline
CLAUDE.md                  # project-level instructions Claude loads on every turn
progress.md                # the only state — start here, write your inputs
```

## Bring-up checklist for a new project

1. **Copy this template** into your project directory.
   ```bash
   cp -R harness-template/.claude harness-template/CLAUDE.md harness-template/progress.md harness-template/pipelines/ <your-project>/
   cd <your-project>
   git init && git add . && git commit -m "harness scaffold"
   ```

2. **Fill in `CLAUDE.md`** — the "Project-specific configuration" section:
   compute backend (local / SLURM cluster name / k8s), project root path on the
   compute backend, conda env, input data layout. Claude reads this on every turn.

3. **Edit `.claude/settings.json` permissions allowlist** — add specific
   hostname patterns (`Bash(ssh <your-cluster>:*)`) and any shell tools your
   pipeline needs. Be specific so the agent doesn't get prompted for permission
   on every command.

4. **Write a pipeline template** at `pipelines/<your_pipeline>.md`. Copy
   `pipelines/_TEMPLATE.md` and fill in:
   - `## Plan` — one bullet per step, format: `- ☐ <step_id>   short description; key params`
   - `## Gates` — one machine-checkable assertion per step. Be specific:
     `results/<step>/output.csv exists; n_rows >= 1000; column 'label' present`
   - `## Defaults` — non-obvious assumptions

5. **Optional: write skills** under `.claude/skills/<domain>-<verb>/SKILL.md`
   for verbs you'll re-use. Skills are how the executor learns the *correct
   way* to run things in your environment (e.g. SLURM headers, conda activation,
   data-layout conventions). Skip this for ad-hoc projects; add when patterns
   start repeating across steps.

6. **Fill in `progress.md`**:
   - `## Pipeline`: the name (matches `pipelines/<name>.md`)
   - `## Sample(s)` (or `## Inputs`): IDs / paths the pipeline operates on
   - Leave `## Plan` empty — the planner fills it on the first tick.

7. **Make hooks executable**:
   ```bash
   chmod +x .claude/hooks/*.sh
   ```

8. **Open Claude Code and run `/tick`.** Watch the orchestrator route to the
   planner; the planner fills in `## Plan` from your pipeline template; subsequent
   ticks dispatch executor → reviewer → executor → reviewer until done.

## Operating rules

| Goal | Command |
|---|---|
| Run one step | `/tick` |
| Pause the loop | `touch ~/.claude/.tick_paused` |
| Resume | `rm ~/.claude/.tick_paused` |
| Hard stop | append `## Status: complete` to `progress.md` |
| Audit trail | `git log progress.md` and `cat .audit.log` |
| Job history (SLURM) | `cat .jobs.log` |
| Re-run a reviewed step | edit `progress.md`: drop `(reviewed)` from the line |
| Force re-execute | edit `progress.md`: change `☑` → `☐` on the line |
| Inject manual feedback | edit `progress.md`: add a `- ☐ <id> rejected: <reason>` line under `## Review feedback` |

## What makes this design portable

- **One state file** (`progress.md`). Crash-safe, git-versioned, human-editable.
- **The orchestrator never does work.** It routes; subagents work. So porting
  to a new pipeline is "write a new pipeline template + maybe new skills" —
  no orchestrator changes.
- **Subagents are stateless.** Each tick spawns a fresh context that reads
  `progress.md` from disk. No hidden state to migrate.
- **Tool allowlists in `settings.json`** — explicit, reviewable, scoped per
  command pattern. New project = new allowlist patterns, that's it.
- **Hooks are bash + tiny inline python.** No framework, no plugin system.
  Replace any of them without touching the rest.

## Anti-patterns to avoid

- Don't have the orchestrator read artifacts or run gates. It must remain pure.
- Don't have the executor retry on failure. Failures go to `## Review feedback`
  and the next tick decides what to do — that decision deserves its own clean
  context.
- Don't split a logical step across multiple plan items just to make each
  smaller. Each plan item should be one sbatch / one process / one decision.
- Don't write evidence as adjectives ("looks good"). Always concrete numbers.
