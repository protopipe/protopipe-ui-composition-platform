---
name: grill-session
description: Coordinate a Grill Session for one new or existing Gherkin feature, from the user story and three independent interviews through arc42, BDD, Sol review, performance testing and a pull request.
---

# Grill Session

Astra coordinates. Speak concise aviation English. State the action, result and any open decision. Use natural English for all repository and PR content. Use terse English only for unambiguous internal tasks.

## Start or resume

1. Open with “As a [role], I want to [action], in order to [outcome].” Reuse the user's wording. Confirm gaps. Identify the target under `tests/bdd/features/`.
2. Check the worktree and existing branches. Fetch the agreed base once, then record its branch ref as `BASE_REF` (for example, `origin/main`) and its resolved commit as `BASE_SHA=$(git rev-parse "$BASE_REF")` in the session record. Use `BASE_SHA` for local branch creation and the final diff, and `BASE_REF` as the PR base. Do not silently refresh or switch bases mid-session. For example: `git switch -c feature/page-artifact-type "$BASE_SHA"`. Resume the matching branch if it exists. Preserve local work. Isolate other features on separate branches or worktrees. Keep the feature, steps, design, tests and implementation together.
3. Keep a short session record in the conversation. Track branch, path, story, answered questions with sources, open questions, next example, review findings and test evidence. On resume, compare with the branch diff and repeat any invalidated step.

## Run in order

- **Discovery.** Follow [Three Amigos](../three-amigos/SKILL.md). Launch three separate Luna agents with minimal context. Keep each role through the rounds. Astra groups questions for the user. Stop at open questions. Write or update the target file when all answers agree. Preserve existing coverage. Run the [format check](pilot.md) on the target. Resolve gaps with the Amigos before design.
- **Design.** Follow [Grill Design](../grill-design/SKILL.md). Agree on measurable criteria and update arc42 on this branch before code. Return new behavior questions to discovery.
- **Delivery.** Follow [Grill Delivery](../grill-delivery/SKILL.md). Assign Luna one example or refactoring at a time. Use Sol for independent review. Require real review and measurement evidence. Report a missing capability explicitly and keep its step open.
- **Publish.** Verify `git diff --name-status "$BASE_SHA"...HEAD -- '*.feature'` lists only the intended file. Check for uncommitted work. After all checks pass, push the branch and create one English PR with `gh pr create --base "${BASE_REF#origin/}"` (for an `origin/*` ref) when authorized. Include story, rules covered, design links, challenges and solutions, review outcome, test commands, measured results against targets and residual risks. Verify and return the PR URL. Leave merging to the maintainer.

## Delegate

Select available Luna and Sol models by family. Give each agent only the required paths, evidence and a single task. Avoid concurrent writes to the same file.

> Luna. Test the first example. Edit only the step definitions. Run the focused test. Report the failing assertion and command. Stop before production changes.

> Sol. Review this green diff against the agreed rules and next cases. Return file, line, risk and smallest useful change for each finding. Otherwise confirm approval.
