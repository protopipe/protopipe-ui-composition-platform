---
name: grill-delivery
description: Implement agreed examples with Luna, repeat Sol review and refactoring, then prove quality targets before opening a PR.
---

# Grill Delivery

Start with the agreed feature file, updated arc42 design, measurable targets and performance plan. Follow [Composer verification](../composer-dev-verification/SKILL.md) from the first test.

## Luna implements one example at a time

1. Pick the easiest independent example. Reuse steps. Add missing bindings. Run it via Compose. The dev runner selects `@WIP`. Tag only work in progress and check that the intended example actually ran.
2. Record the expected failing assertion. Fix undefined steps and environment failures first. If behavior already passes, verify the assertions and retain the regression test. Do not break working code to manufacture red.
3. **Fake It.** Implement the simplest answer that passes. Add a contrasting example and generalize the solution. Never bypass validation or hard-code test identities. Remove temporary fakes from production before review.
4. Repeat for every agreed example. Remove temporary WIP tags from completed behavior. Run the normal non-WIP suite. Inspect counts and skips. A green feature requires every agreed example to run and pass.

## Sol reviews the green feature

Give Sol the diff, rules, expected extensions, design and test evidence. Check Clean Code in Smalltalk style. Prefer short intention-revealing methods, one level of abstraction, cohesive responsibilities and simple message sends. Inspect cyclomatic complexity and nesting in changed functions. Reduce independent branches where useful. Test extensibility against concrete next examples. Avoid speculative abstractions.

Sol returns actionable findings or explicit approval. Luna addresses one finding at a time and reruns tests. Sol reviews the updated diff. Repeat until Sol approves. Escalate conflicting requirements to the Amigos.

## Verify quality and publish

Run the planned performance tests. Start with `podman-compose -f compose.yaml --profile load run --rm test-load` for Composer smoke coverage. Add a focused k6 script under `tests/load/` when the smoke test misses the feature path or threshold. Run that script via the mounted `/scripts` directory. Record workload, environment, command, thresholds and actual results. Run the agreed checks for other quality criteria too.

On failure, send the evidence to Luna. Repeat tests, Sol review and measurements after changes. Keep failed or missing checks open. Reconcile arc42 with the verified design. Return evidence to the coordinator for the English PR, including challenges and how they were solved.
