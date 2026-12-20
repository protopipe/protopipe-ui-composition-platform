@WIP
Feature: Page artifact type
  As a product manager,
  I want to declare whether a page renders an RFA or an IFA
  in order to make its interaction capabilities explicit.

  Rule: Every renderable GET page requires a path and artifact type.

    Example: Missing page path
      Given an otherwise valid RFA page config without a path
      When the page config is submitted for registration
      Then registration returns HTTP 400 with a field error for "path"

    Example: Missing artifact type
      Given an otherwise valid page config for "/home" without a type
      When the page config is submitted for registration
      Then registration returns HTTP 400 with a field error for "type"

  Rule: RFA pages render deterministic server-side output and cannot declare interaction configuration.

    Example: An RFA page renders without interaction actions
      Given a valid RFA page config for path "/home"
      When the page is rendered twice with the same input
      Then both server-side outputs are identical

    Example: An RFA page declares interaction actions
      Given a registered RFA page at "/home"
      And a replacement RFA page config for "/home"
      And the page config has one valid interaction action
      When the page config is submitted for registration
      Then registration returns HTTP 400 with a field error for "interaction"
      And the previously saved page config is preserved

  Rule: IFA pages render deterministic initial server-side output and require at least one valid interaction action.

    Example: An IFA page renders deterministic initial output with a publish action
      Given a valid IFA page config for path "/home" with a publish action using logical reference "cart.commands"
      When the page is rendered twice with the same input
      Then both initial server-side outputs are identical

    Example: An IFA page uses a consume action
      Given a valid IFA page config for path "/home" with a consume action using logical reference "cart.responses"
      When the page config is submitted for registration
      Then registration returns HTTP 201

    Example: An IFA page uses both action directions and extensible properties
      Given a valid IFA page config for path "/home" with a publish action using logical reference "cart.commands"
      And the action also has a consume reference "cart.responses" and an extra property
      When the page config is submitted for registration
      Then registration returns HTTP 201

    Example: An IFA page has no interaction actions
      Given a registered RFA page at "/home"
      And a replacement IFA page config for "/home" with an empty interaction actions map
      When the page config is submitted for registration
      Then registration returns HTTP 400 with a field error for "interaction.actions"
      And the previously saved page config is preserved

  Rule: Each IFA action must publish or consume through at least one nonblank logical reference.

    Example: An IFA action has a blank logical reference
      Given an IFA action with a blank publish reference
      When the page config is submitted for registration
      Then registration returns HTTP 400 with a field error for "interaction.actions"

    Example: An IFA action declares no direction
      Given an IFA action with no publish or consume reference
      When the page config is submitted for registration
      Then registration returns HTTP 400 with a field error for "interaction.actions"
