# Try a Grill Session

Ask the coordinator to “Run a discovery-only Grill Session for page artifact type. Stop before editing files.” The target feature file is `tests/bdd/features/boundedcontext/composer/01-page/artifact-type.feature`. Use the current page rules as evidence. Each of the three agents should ask independently. Give one example as an answer. Check that the coordinator proposes its rule, requests missing examples and waits for answers. Resume with the recorded answers. A dry run ends with proposed Gherkin in chat.

## Sample exchange

**Product**. Who needs this constraint?
**Answer**. The page author needs to detect incompatible configuration before rendering.

**Development**. Which combination is invalid?
**Answer**. An RFA page cannot declare interaction configuration.

**Testing**. What can the author observe?
**Answer**. Validation rejects the configuration. The page is never rendered.

This illustrates one rule. It is not the complete page specification.

```gherkin
Feature: Page artifact type
  As a page author,
  I want to validate the interaction settings of a page
  in order to catch configuration errors before rendering.

  Rule: An RFA page cannot declare interaction settings

    Example: An RFA page declares interaction settings
      Given an RFA page with interaction settings
      When the page configuration is validated
      Then validation fails
      And the page is not rendered
```

## Check the format

Run from the repository root with Python 3. Use an isolated environment.

```sh
python3 -m venv /tmp/grill-venv
/tmp/grill-venv/bin/python -m pip install gherkin-official==32.2.0
sed -n '/^```gherkin$/,/^```$/p' skills/grill-session/pilot.md | sed '1d;$d' > /tmp/grill.feature
/tmp/grill-venv/bin/python skills/grill-session/check_feature.py /tmp/grill.feature
```

Expect success. Delete the example and its steps and run again. Expect failure. Use the same checker on the target file after discovery. This checks structure only. The Amigos check meaning and coverage. Compose runs the actual steps.

Run the repeatable checks with
`/tmp/grill-venv/bin/python -B skills/grill-session/test_check_feature.py`.
They cover the pilot, story wording, a missing rule, a missing example,
the wrong example keyword and a missing outcome.
