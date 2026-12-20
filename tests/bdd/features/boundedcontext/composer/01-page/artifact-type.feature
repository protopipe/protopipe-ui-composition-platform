Feature: Page artifact type
  As a product manager,
  I want to declare whether a page renders an RFA or an IFA
  in order to make its interaction capabilities explicit.

  Rule: Every renderable GET page requires a path and artifact type.

    Example: Missing page path
      Given an RFA page at "/home" ready for registration
      And the page omits "path"
      When I submit the page for registration
      Then the response status should be 400
      And the response should contain "path"

    Example: Missing artifact type
      Given an RFA page at "/home" ready for registration
      And the page omits "type"
      When I submit the page for registration
      Then the response status should be 400
      And the response should contain "type"

  Rule: RFA pages render deterministic server-side output and cannot declare interaction configuration.

    Example: A render-only page produces the same result twice
      Given an RFA page at "/home" ready for registration
      And a registered RFA "artifact":
        """
        function(context) { return "Catalog"; }
        """
      When I register the page and render it twice
      Then the response should contain "Catalog"

    Example: A rejected RFA replacement leaves the active page unchanged
      Given an RFA page at "/home" ready for registration
      And the page is already registered
      And the interaction settings are:
        """
        {"actions":{"add":{"publish":"cart.commands"}}}
        """
      When I submit the page for registration
      Then the response status should be 400
      And the response should contain "interaction"
      And the previously saved page config is preserved

  Rule: IFA pages render deterministic initial output and require at least one interactive action.

    Example: A page that only publishes renders the same initial content twice
      Given an IFA page at "/home" ready for registration
      And the interaction settings are:
        """
        {"actions":{"add":{"publish":"cart.commands"}}}
        """
      And a registered RFA "artifact":
        """
        function(context) { return "Shopping cart"; }
        """
      When I register the page and render it twice
      Then the response should contain "Shopping cart"

    Example: A stock ticker only consumes updates
      Given an IFA page at "/home" ready for registration
      And the interaction settings are:
        """
        {"actions":{"watch":{"consume":"stock.updates"}}}
        """
      When I submit the page for registration
      Then the response status should be 201

    Example: An action can receive asynchronous replies and carry extension properties
      Given an IFA page at "/home" ready for registration
      And the interaction settings are:
        """
        {"actions":{"add":{"publish":"cart.commands","consume":"cart.responses","version":2}}}
        """
      When I submit the page for registration
      Then the response status should be 201
      And the response should contain "version"

    Example: An empty action map cannot replace a working page
      Given an RFA page at "/home" ready for registration
      And the page is already registered
      And an IFA page at "/home" ready for registration
      And the interaction settings are:
        """
        {"actions":{}}
        """
      When I submit the page for registration
      Then the response status should be 400
      And the response should contain "interaction.actions"
      And the previously saved page config is preserved

  Rule: Each action needs a nonblank logical publish or consume channel.

    Example: A blank publish channel is invalid
      Given an IFA page at "/home" ready for registration
      And the interaction settings are:
        """
        {"actions":{"add":{"publish":" "}}}
        """
      When I submit the page for registration
      Then the response status should be 400
      And the response should contain "interaction.actions"

    Example: A valid action cannot hide an action without a direction
      Given an IFA page at "/home" ready for registration
      And the interaction settings are:
        """
        {"actions":{"add":{"publish":"cart.commands"},"remove":{}}}
        """
      When I submit the page for registration
      Then the response status should be 400
      And the response should contain "interaction.actions"
