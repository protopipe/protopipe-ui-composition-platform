---
name: grill-design
description: Use after a Three Amigos conversation and before coding a feature to turn agreed behavior into a reviewed design, updated arc42 quality requirements, and a measurable performance test plan.
---

# Grill Design

Use this skill after Product, Development, and Testing have completed the Three Amigos discussion, and before implementation begins. The goal is a small, testable design that preserves agreed behavior and architecture.

## Workflow

1. Record the feature goal, user-visible outcomes, examples, constraints, and unresolved questions from Three Amigos. Resolve blocking ambiguity with the group before coding.
2. Read `skills/architecture-docs-governance/SKILL.md` and follow its required indexes, relevant ADR/arc42 review, and canonical `protopipe/noesis` check. Do not silently contradict accepted decisions.
3. Describe the design: affected components and boundaries, request/data flow, failure and fallback behavior, configuration, and observability. Prefer existing patterns; identify any decision needing an ADR.
4. Update the relevant arc42 chapters in the same feature branch as the design/implementation. State measurable quality requirements, including thresholds, workload, and measurement method. Keep descriptions aligned with the eventual implementation.
5. Write a performance test plan that names the endpoint or operation, representative workload, concurrency, duration or sample count, environment, metric, and pass/fail threshold. Include warm-up and repeated runs when useful. Make the plan runnable and record how results will be reported; do not claim results before running it.
6. Review the design and test plan with the Three Amigos before coding. Then implement, run the agreed checks, and update arc42 again if implementation changes the design.

## Example

For proxy page rendering, agree that the first response chunk must arrive within 300 ms at 50 concurrent requests. Document the streaming boundary and timeout behavior in the relevant runtime and quality chapters. Plan a 5-minute load run against a fixed 1 KiB-chunk upstream, record time-to-first-byte p50/p95 and error rate, and pass only if p95 is at most 300 ms with errors below 0.1%. Review these numbers and the workload with all three roles before implementation.

The numbers above are illustrative. Agree on targets before implementation.
Record them in `doc/arc42/10-quality-requirements.md`. Link the affected
building blocks or runtime flow in chapters 05 or 06. Mark planned behavior
as proposed until verified. Specify separate checks for criteria that load
tests cannot establish, such as privacy or deterministic output.
