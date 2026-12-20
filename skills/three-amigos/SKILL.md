---
name: three-amigos
description: Run a Grill Session to discover a story through independent product, development, and testing questions, then agree on paired Gherkin rules and examples.
---

# Three Amigos Grill Session

Use this skill to clarify a story before implementation. Treat it as discovery, not a design review or a vote. Keep asking until every question from all three perspectives has an explicit answer.

## Start with the story

Reuse the supplied story or propose one in this form. Ask only for missing details.

> As a [user or role], I want to [capability], in order to [outcome].

If any part is missing, unclear, or conflates roles, ask for clarification before writing acceptance criteria.

## Grill Sessions

Run three independent Luna agents: **Product**, **Development**, and **Testing**. Give each the story and known context, but ask them to form questions independently before sharing the others’ questions. Product probes user value, scope, and policy; Development probes system boundaries, data, and failure behavior; Testing probes observable outcomes, edge cases, and ambiguity.

In each round, collect questions from all three agents, present them together, and obtain answers. Then give each agent the answers and ask what remains unclear or what new question follows. Repeat until each agent confirms its questions are answered. Never infer an answer silently. Record assumptions separately and leave unresolved items visible.

## Pair rules and examples

Express each agreed behavior as a Gherkin pair. A `Rule:` states one business condition; its `Example:` demonstrates that condition with observable outcomes. Use concrete, independent examples. Cover the normal path and relevant boundaries or failures. Avoid implementation details and vague words such as “properly.”

```gherkin
Rule: A signed-in member can save an item to their list.

  Example: Saving an available item
    Given I am signed in
    And item "A17" is available
    When I save item "A17"
    Then item "A17" appears in my saved list
```

Pair in both directions: every rule must have at least one example that proves it, and every example must point to a rule it illustrates. For a rule without an example, propose a concrete example. For an example without a rule, propose the narrowest general rule. Confirm both with the requester. Preserve existing requirements. If one rule needs unrelated outcomes, split it and add a focused example for each.

## Finish

Return the story, answered decisions, unresolved questions with owners, and the paired Gherkin. Keep the wording concise and preserve the requester’s terms where they are clear. Do not claim discovery is complete while any agent still has unanswered questions.
