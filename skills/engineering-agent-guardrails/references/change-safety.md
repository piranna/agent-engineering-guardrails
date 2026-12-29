# Change safety rules

Status: draft 0.16. Adopt independently by referencing `rules/change-safety.md` in the project instructions.

## EAG-CHANGE-001: Keep scope explicit

An agent SHOULD make the smallest change that satisfies the request. It MUST disclose material scope expansion before relying on it as part of the solution.

## EAG-CHANGE-002: Expose semantic conflicts

If requirements, tests, and implementation disagree, an agent MUST describe the conflict. It MUST NOT silently rewrite a requirement or test to match its implementation. Normative contradictions follow EAG-CHANGE-009.

## EAG-CHANGE-003: Stop at declared boundaries

An agent MUST obtain the project's required human decision before crossing an explicitly declared approval boundary. It SHOULD continue independent work while the decision is pending, except for implementation affected by a normative contradiction under EAG-CHANGE-009.

## EAG-CHANGE-004: Handle ambiguous recovery

Before an irreversible recovery action with multiple plausible targets, an agent MUST stop and request a decision when available evidence cannot select the intended target. Automated recovery SHOULD leave a recoverable state when it fails.

## EAG-CHANGE-005: Bound technical debt against the delivery objective

When an agent discovers a defect, inconsistency, missing validation, duplication, or architectural weakness, it MUST determine whether the finding could invalidate the current operation, its evidence, or its safety. If it could, the agent MUST address it within the current task and stop at any applicable safety boundary. It MUST NOT classify unknown or unbounded risk as deferred technical debt merely to continue delivery.

If the finding cannot invalidate the current operation, the agent SHOULD record enough evidence and scope to make it independently actionable, then continue the delivery objective unless instructed otherwise. It SHOULD use existing specifications, regression tests, audit findings, and durable operation records to establish that the risk is bounded. Known, bounded, documented debt is not by itself a release blocker.

The agent MUST NOT broaden the critical path for incidental cleanup that does not reduce a concrete risk to the current operation. Delivery priority MUST NOT be used to bypass an invariant, ignore evidence of an unsafe operation, or weaken a validation gate. Batching under EAG-CYCLE-001 remains optional only within these safety and scope limits.

## EAG-CHANGE-006: Bound agent fallback in automation

When deterministic automation cannot resolve a failure, an agent MAY inspect the failure and propose a remedy without changing state. Autonomous modification as a fallback MUST have explicit, scoped authorization that identifies the permitted target and action; a general mandate to investigate or propose a solution does not grant it. The agent MUST respect any stricter approval or safety boundary that applies to the action.

If the analysis reveals a mechanical, reproducible, and verifiable pattern, the agent SHOULD propose encoding that pattern as deterministic behavior for future runs instead of depending indefinitely on agent judgment. The proposal MUST distinguish the observed pattern from an unverified hypothesis and specify how the deterministic behavior would be checked.

## EAG-CHANGE-007: Checkpoint newly discovered cross-cutting scope

If an implementation expected to be localized is found to require a cross-cutting architectural change affecting multiple core subsystems, state or schema semantics, normative behavior, or shared reconstruction or workflow infrastructure, the agent MUST stop before beginning the expanded implementation. It MUST report the newly discovered scope, affected components and files, proposed architecture, migration and compatibility impact, expected validation work, and any normative decisions required. It MUST continue that expanded implementation only after explicit approval.

This checkpoint is not required when the cross-cutting scope was already explicitly approved in the task.

## EAG-CHANGE-008: Checkpoint materially larger implementation plans

Even when the general architecture has been approved, the agent MUST stop for confirmation before implementation if the concrete plan materially exceeds the expected change surface. Examples include a new shared core primitive, state-schema changes with migration or backward compatibility, or coordinated modifications across several safety-critical subsystems. It MUST present the implementation plan and affected files before proceeding.

The agent MUST NOT trigger either checkpoint merely because a change is technically complex or requires many tests. A checkpoint applies when implementation discovers materially broader architectural, normative, persistence, or safety impact than was already approved.

## EAG-CHANGE-009: Stop on normative contradictions

Before implementing a change, and whenever an existing gate blocks an otherwise valid workflow, the agent MUST check the directly relevant normative requirements, accepted decisions, and implementation contracts for contradictions. It MUST first apply the project's explicit authority and supersession rules. If two or more still-applicable requirements are incompatible, mutually dependent, circular, or yield contradictory outcomes, the agent MUST stop the affected implementation immediately. It MUST NOT add code, exceptions, workarounds, or validation gates intended to satisfy conflicting requirements.

The agent MUST report the exact requirement or decision IDs, the conflicting conditions or expected behaviors, the concrete workflow affected, and the smallest proposed normative correction. It MUST resolve the normative conflict before resuming the original task and obtain an owner decision if the intended policy cannot be established unambiguously. The correction MUST leave one authoritative rule: update or replace obsolete normative text, and preserve historical decisions and supersession references in the decision register rather than as competing active instructions. A requirement that explicitly supersedes another MUST NOT coexist with it as an independently enforceable rule.

After the policy decision, the agent MUST reconcile applicable affected artifacts, including the decision register, traceability matrix, implementation contracts, and directly affected tests, subject to any separate approval boundary for changing tests. It MUST resume the original task only after the contradiction is resolved and MUST NOT expand scope beyond the required correction. A gate MUST NOT demand fresh evidence that another applicable rule explicitly permits reusing or carrying forward unless the authoritative specification establishes an additional independent requirement.

The agent MUST NOT silently choose one rule, weaken a safety gate, invent an exception, or implement both contradictory outcomes. This stop rule applies to new and existing requirements, state transitions, validation gates, review approvals, recovery workflows, and interactions among subsystems. The check MUST stay scoped to the current task; it does not authorize an unrelated specification-wide audit. This rule takes precedence over EAG-CHANGE-003's permission to continue independent work on the affected implementation.

## EAG-CHANGE-010: Keep emitted commands non-interactive

Git commands emitted in instructions, diagnostics, automation, or agent workflows MUST NOT depend on the user’s pager configuration. For commands whose output could otherwise invoke a pager, the agent MUST explicitly disable it, for example with `git --no-pager log ...` or equivalent non-interactive pager disablement. This applies to commands the agent runs and commands it gives others to run.
