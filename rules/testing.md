# Testing rules

Status: draft 0.15. Adopt independently by referencing `rules/testing.md` in the project instructions.

## EAG-TEST-000: Read applicable agent instructions first

Before implementing a change, an agent MUST read the applicable `AGENTS.md` files and the local rule files they explicitly adopt, when those files are available. It MUST identify the repository's relevant validation workflow before choosing tests. If an expected instruction file is unavailable, it MUST say so rather than assume its contents.

## EAG-TEST-001: Explain existing test failures

An agent MUST NOT alter or delete an existing test merely to make an implementation pass. If the test appears incorrect, the agent MUST identify the specific conflict among test, requirements, and observed behavior before changing it. Where a project requires approval for existing test changes, the agent MUST wait for that approval.

## EAG-TEST-002: Preserve quality gates

An agent MUST NOT reduce an existing coverage threshold, disable a test, suppress a diagnostic, or weaken another configured quality gate to make its change pass. A requested change to a gate MUST be made explicit and justified.

## EAG-TEST-003: Validate the relevant change

An agent SHOULD first run the smallest meaningful check, then run applicable project gates before claiming completion. It MUST state which checks ran, their outcomes, and which required checks could not run.

## EAG-TEST-004: Avoid redundant canonical validation

When a repository's pre-commit workflow is documented or verified to run the canonical validation gates, an agent SHOULD use the smallest relevant tests and checks while iterating. It MUST NOT manually reproduce the full suite merely to run the same canonical gates again through pre-commit. When full acceptance is required under EAG-TEST-014 or a project boundary, it SHOULD run the verified canonical workflow once at that boundary and report its observed result.

After that validation, a behavior-affecting change invalidates the result for the changed code; the agent MUST complete applicable canonical validation for affected behavior before claiming the changed code is validated, following EAG-TEST-005 and EAG-TEST-012 for when and what to rerun. A full-suite rerun MAY also be used when explicitly needed for diagnosis. Formatting-only or equivalent mechanical changes require only the affected checks, provided the agent can establish that the change does not affect behavior or invalidate other gates. The agent MUST run any required gate not covered by pre-commit separately; it MUST NOT infer coverage from the workflow's name alone.

## EAG-TEST-005: Return to focused checks after full-validation failures

After a failed or incomplete full validation, an agent MUST NOT rerun it immediately after each fix. It MUST return to focused validation, review all known failures and affected call sites, and complete the related implementation and code review before another full run. It SHOULD rerun full validation when the implementation is believed final. A behavior-affecting edit after a full run invalidates that result for the edited code, but does not by itself justify an immediate full rerun. A full run MAY be used earlier when explicitly needed to diagnose an issue that focused checks cannot resolve.

## EAG-TEST-006: Do not iterate using the complete pytest suite

In projects that use pytest, an agent MUST run only tests related to the changed behavior during iteration. It MUST NOT use the complete pytest suite as a discovery, debugging, or iterative development loop. After a full-suite run exposes an issue, it MUST return to focused tests until the known issues, implementation work, and code review are complete. It SHOULD then run the complete suite through the applicable pre-push or final canonical validation, if that workflow requires it. An explicit user request or a diagnostic need that focused checks cannot resolve MAY justify an earlier full-suite run. The agent MUST NOT skip any separately required gate.

## EAG-TEST-007: Match validation to nonbehavioral changes

A change limited to documentation, formatting, comments, or static metadata does not by itself justify running the complete test suite. An agent SHOULD run only checks affected by that change, after verifying that it cannot affect generated artifacts, runtime behavior, test discovery, packaging, or another required gate. If such an effect is plausible, the agent MUST validate the affected behavior or gate. An explicit project or user requirement for full validation still applies.

## EAG-TEST-008: Validate incrementally with an impact-based test set

During implementation iterations, an agent MUST run the smallest test set that provides meaningful confidence for the changed code: its owning unit tests, known direct-consumer tests, and directly affected integration tests. It MUST NOT rerun the complete suite after every incremental change. It MUST expand the focused set when impact analysis identifies additional affected behavior.

## EAG-TEST-009: Identify primary test ownership

Every production module SHOULD have an identifiable primary test suite that provides complete statement and branch coverage of its behavior where practical. When a production module changes, the agent MUST run its owning tests and tests for directly affected consumers. A strict one-source-file/one-test-file naming relationship is preferred when it improves discoverability, but is not required when responsibilities naturally span modules.

## EAG-TEST-010: Scope coverage to changed code during iteration

During incremental development, an agent MUST establish 100% statement and branch coverage for the changed or relevant production code using the focused test set. It MUST NOT require recomputing repository-wide coverage after every iteration. If complete focused coverage is impractical or cannot be measured reliably, the agent MUST report the gap and reason rather than claim the target was met. Repository-wide 100% statement and branch coverage remains a release or integration gate.

## EAG-TEST-011: Run the complete validation gate at the boundary

The agent MUST run the complete suite and repository-wide coverage at a required push, release, merge, or integration acceptance boundary, and at other L3 checkpoints defined in EAG-TEST-014. A localized production fix does not by itself require L3 when its required focused gates cover the affected behavior and no independent policy requires full acceptance. The agent MUST NOT repeatedly run the complete suite in one implementation cycle unless later changes materially affect previously validated behavior or another required gate demands it. It MUST use a verified canonical workflow when it covers these gates and run missing gates separately.

## EAG-TEST-012: Reuse still-valid results

If a validation command has passed for the current relevant code state, the agent MUST NOT rerun it after changes that cannot affect its inputs, assumptions, or validated behavior. It MUST rerun the checks whose inputs or assumptions changed. A prior result MUST NOT be presented as validating behavior changed after that result.

## EAG-TEST-013: Scope static checks during iteration

During iteration, an agent SHOULD run targeted formatter, linter, and type checks where the tools support reliable scoping. It MUST run repository-wide static validation at the final integration gate, using the verified canonical workflow where applicable. If a tool cannot scope reliably, the agent MUST use the required broader check rather than infer a pass.

## EAG-TEST-014: Escalate validation by cost and boundary

Use four validation levels. Preserve the project's test-ownership, coverage, fail-closed, and approval rules at every level. A higher-level pass never excuses a known lower-level failure. Use commands already defined by the project; do not invent alternate commands when `AGENTS.md` or another authoritative local workflow defines them.

### L0 — Static validation

L0 supplies very cheap development feedback through the repository's applicable equivalents of lint, format check, bytecode or syntax compilation, type checks, and `git diff --check` (for example Ruff, compileall, and mypy in a Python project). The agent MAY run L0 freely and SHOULD normally run relevant checks before treating a logical code change as stable. L0 belongs in the development loop, not just the final acceptance gate. If a formatter, fixer, or generator mutates tracked artifacts, prior validation affected by that mutation is stale and MUST be rerun as appropriate.

### L1 — Unit owner

L1 is the fast deterministic unit owner for a changed production module. Where project policy requires a 1:1 owner, every changed module MUST have and run that owner. The owner MUST independently demonstrate 100% statement and branch coverage of the module's behavior where practical; any gap MUST be reported rather than treated as a pass. L1 SHOULD run after each coherent logical production change and be cheap enough to repeat. Mocks and fakes MAY isolate module behavior. Passing L1 MUST NOT replace L2 when real Git, filesystem, process, or other external semantics matter.

### L2 — Focused integration owner

L2 validates directly affected cross-module and real-system behavior, typically in tens of seconds to roughly a minute. Run it after the implementation stabilizes under L0/L1, rather than after every small edit. L2 is REQUIRED when changed behavior crosses a real boundary that mocks cannot faithfully represent, including Git repositories, refs, rebase or cherry-pick, journal/state reconciliation, checkpoint/recovery, CAS, subprocess behavior, or filesystem semantics. Before code is exercised against a real operation, such as a Mozilla pipeline operation, the corresponding focused integration owner MUST be green. Prefer that owner over the full suite during iteration. A passing L2 MUST NOT override an L1 failure.

### L3 — Full acceptance

L3 is repository-wide acceptance and MUST NOT be an iterative discovery or debugging loop. The project MUST identify its canonical full-acceptance command; for example, the Mozilla pipeline currently uses `poetry run pre-commit run --all-files --show-diff-on-failure`. Run L3 at meaningful acceptance checkpoints: architectural or cross-cutting production changes, shared primitives with broad consumers, normative production behavior changes, release or merge acceptance, and other repository-wide interaction risks. A localized fix does not automatically require L3 merely because production code changed when required L0/L1/L2 adequately cover it and no independent policy requires full acceptance. If L3 fails, identify the cheaper owning layer, reproduce and fix there, rerun affected L0/L1/L2, and rerun L3 only when repository-wide acceptance is justified. Never use L3 to discover a failure a cheaper owner could expose.

### Invalidation and real-operation boundary

Source mutation makes affected L1 and L2 results stale and makes a prior L3 result stale for changed behavior. Formatter, fixer, or generator mutation makes prior validation of affected artifacts stale. A later expensive green result can establish acceptance, but iteration SHOULD return to the cheapest layer able to detect the relevant defect. Being about to run a real operation does not itself require L3: relevant L0 checks, affected L1 owners, and the focused L2 owner for that operation MUST be green first. Require L3 additionally only when its scope/risk criteria or an explicit project, release, or user requirement applies.
