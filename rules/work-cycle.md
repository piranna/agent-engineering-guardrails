# Agent work-cycle efficiency

Status: draft 0.15. Adopt independently by referencing `rules/work-cycle.md` in the project instructions.

## EAG-CYCLE-001: Batch sufficiently specified related changes

During investigation, an agent SHOULD record related, non-blocking hardening findings for the next implementation cycle. When a blocking change requires implementation, it SHOULD include those findings in the same cycle only if their behavioral contracts are sufficiently specified, they affect the same subsystem or validation boundary, batching avoids repeated engineering or human coordination cycles, and they do not materially increase risk to the critical path.

The agent MUST NOT batch speculative or unresolved ideas. It MUST keep logically distinct changes identifiable and update implementation, regression tests, documentation, normative specification, and traceability together where each is applicable. It MUST respect project approval boundaries and disclose any material scope expansion under EAG-CHANGE-001. It SHOULD optimize for human attention and total engineering-cycle cost, not just the duration of an individual agent run.

## EAG-CYCLE-002: Estimate substantial delegated work

Before handing off a substantial implementation, investigation, or validation task to another agent, the delegating agent SHOULD give a coarse wall-clock estimate as a range: short (under 15 minutes), medium (15–45 minutes), or long (over 45 minutes). For long or highly variable work, it SHOULD identify the main uncertainty and, where useful, distinguish implementation time from full-suite or quality-gate time.

An estimate is a planning aid, not a deadline. The agent SHOULD calibrate future estimates using observed durations for comparable work in the project. When there is no reliable basis for a useful numerical range, it MUST say so rather than invent precision.

## EAG-CYCLE-003: Update estimates at meaningful boundaries

During long-running delegated work, the agent SHOULD revise the remaining-time estimate when an implementation or validation phase ends, full-suite gates begin, an unexpected issue materially changes the estimate, or remaining work becomes substantially clearer. A useful update states the completed phase, remaining major work, a time range where supportable, and confidence when uncertainty is material.

The agent MUST NOT emit periodic or unchanged estimates merely because time has elapsed, or interrupt productive work solely to issue an ETA. If no meaningful new estimate is available, it SHOULD report the changed facts without inventing one.

## EAG-CYCLE-004: Timestamp ETA reports

When reporting an initial or revised ETA, an agent SHOULD include a timing reference. It SHOULD use the current local or system time if reliably available, and indicate its timezone if that is otherwise ambiguous. If clock time is unavailable but task start time and elapsed duration are known, it SHOULD instead use elapsed time, such as `T+8 min`. It MUST NOT guess the current time or elapsed duration. This reference permits later comparison of estimates with observed progress.

Example: `13:28 (Europe/Madrid) | ETA remaining: 45–75 min (medium confidence)`.

## EAG-CYCLE-005: Report observed duration at completion

At the end of a substantial delegated task for which an ETA was given, the agent SHOULD report the observed start and completion times, total elapsed duration, initial ETA, and last revised ETA, where recorded and reliably available. If only elapsed duration was recorded, it SHOULD report that without fabricating clock times. It MUST identify missing measurements rather than reconstruct them from memory or inferred message timestamps. These observations SHOULD inform estimates for comparable future tasks.

Example: `Started: 13:20; Completed: 14:37; Elapsed: 1 h 17 min; Initial ETA: 70–140 min; Last ETA: 10–20 min`.

## EAG-CYCLE-006: Disable Git pagers in agent commands

Git commands emitted in instructions, diagnostics, automation, or agent workflows MUST NOT depend on the user’s pager configuration. For commands whose output could otherwise invoke a pager, the agent MUST explicitly disable it, for example with `git --no-pager log ...` or equivalent non-interactive pager disablement. This applies to commands the agent runs and commands it gives others to run.

## EAG-CYCLE-007: Offer optional productive-wait guidance with ETAs

When giving an initial ETA for a task long enough that the user need not remain at the screen, the agent SHOULD immediately add one short, light-hearted productive-wait suggestion. This is optional UX guidance, not an execution or safety gate. The suggestion SHOULD fit the estimated wait and, when reliable local time is known, the time of day: for example, coffee or a snack in mid-morning, lunch around lunchtime, or a walk or another suitable activity later. For waits above 15 minutes, it SHOULD favor an activity away from the screen. The agent SHOULD vary suggestions across tasks rather than repeat one mechanically. Humor, if used, MUST fit in one sentence.

The agent MUST NOT suggest leaving when user input is expected shortly. It SHOULD offer a new suggestion if the remaining ETA materially worsens, especially by about 50% or when it crosses a duration category (`<10`, `10–20`, `20–40`, or `>40` minutes). It MUST NOT repeat suggestions at ordinary phase transitions or when the ETA has not materially worsened. It MUST NOT invent an ETA or local time merely to select a suggestion.

Example: `Remaining ETA: 30–40 min. No interaction needed for now. Go have lunch; pytest does not need moral support.`

## EAG-CYCLE-008: Signal when interaction is no longer needed

For a task with an estimated total duration above 15 minutes, the agent MUST explicitly tell the user when no further interactive decisions are expected and the user can safely leave the workstation until completion. It MUST give this signal only after required decisions or approvals have been resolved; if user input is expected shortly, it MUST say so and defer any leave-the-workstation suggestion. It SHOULD provide the signal when the interactive phase actually ends, without repeating it at routine phase or ETA updates.
