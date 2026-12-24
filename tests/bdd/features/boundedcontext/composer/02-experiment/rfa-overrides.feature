Feature: Experiment RFA overrides
  As a product manager,
  I want an experiment variant to replace a selected RFA,
  so that I can test artifact changes without adding variant logic to RFAs.

  Rule: If a user is assigned to an experiment variant with a targeted RFA replacement, he should see the RFA defined for that variant.

    Scenario Outline: Experiment testing new button globally
      Given a registered page config:
        """
        {
          "path": "/index.html",
          "page_id": "landing",
          "type": "rfa",
          "template": "landing",
          "rfa": "p_landing_v1",
          "timeout_ms": 3000
        }
        """
      And a registered experiment:
        """
        {
          "experiment_id": "cart_rfa_test",
          "variants": [
            {
              "id": "variant_a",
              "weight": 50
            },
            {
              "id": "variant_b",
              "weight": 50,
              "overrides": {
                "rfa": {
                  "old": "a_primary-button_v1",
                  "new": "a_primary-button_v2"
                }
              }
            }
          ]
        }
        """
      And I have accepted the experiment cookie "pp_experiment_cart_rfa_test" with value "<variant_id>"
      And a registered RFA "p_landing_v1":
        """
        function(context, partials) { return "Do you want to try our product?" + partials.include("a_primary-button_v1"); }
        """
      And a registered RFA "a_primary-button_v1":
        """
        function(context) { return "&lt;button&gt;Ok&lt;/button&gt;"; }
        """
      And a registered RFA "a_primary-button_v2":
        """
        function(context) { return "&lt;button&gt;Let's GO!&lt;/button&gt;"; }
        """
      When I request GET /index.html
      Then the response should contain "Do you want to try our product?&lt;button&gt;<expected_button_text>&lt;/button&gt;"

      Examples:
        | variant_id | expected_button_text |
        | variant_a  | Ok                   |
        | variant_b  | Let's GO!            |

  Rule: Targeted RFA replacements do not apply when the current RFA does not match the expected old RFA.

  Rule: Independent matching experiments both apply to their own RFA replacements
    Example: Two teams replace different components on the same Page
      Given a registered page config:
        """
        {"path":"/independent.html","page_id":"independent","type":"rfa","template":"default","rfa":"p_independent_v1","timeout_ms":3000}
        """
      And a registered experiment:
        """
        {"experiment_id":"trend-test","scope":{"path":"/independent.html"},"variants":[{"id":"control","weight":0},{"id":"challenger","weight":100,"overrides":{"rfa":{"old":"o_trend_v1","new":"o_trend_v2"}}}]}
        """
      And a registered experiment:
        """
        {"experiment_id":"button-test","scope":{"path":"/independent.html"},"variants":[{"id":"control","weight":0},{"id":"challenger","weight":100,"overrides":{"rfa":{"old":"a_button_v1","new":"a_button_v2"}}}]}
        """
      And a registered RFA "p_independent_v1":
        """
        function(context, partials) { return partials.include("o_trend_v1") + partials.include("a_button_v1"); }
        """
      And a registered RFA "o_trend_v1":
        """
        function() { return "trend-old"; }
        """
      And a registered RFA "o_trend_v2":
        """
        function() { return "trend-new"; }
        """
      And a registered RFA "a_button_v1":
        """
        function() { return "button-old"; }
        """
      And a registered RFA "a_button_v2":
        """
        function() { return "button-new"; }
        """
      When I have accepted experiment cookies
      And I request GET /independent.html
      Then the response should contain "trend-newbutton-new"
      And the response should set experiment cookies "trend-test" and "button-test"

  Rule: The most specific matching scope determines the replacement for one RFA
    Example: A component namespace replacement wins over a generic replacement
      Given a registered page config:
        """
        {"path":"/specific.html","page_id":"specific","type":"rfa","template":"default","rfa":"p_specific_v1","timeout_ms":3000}
        """
      And a registered experiment:
        """
        {"experiment_id":"generic-rule","scope":{"path":"/specific.html"},"variants":[{"id":"control","weight":0},{"id":"challenger","weight":100,"overrides":{"rfa":{"old":"o_trend_v1","new":"o_trend_v2"}}}]}
        """
      And a registered experiment:
        """
        {"experiment_id":"specific-rule","scope":{"path":"/specific.html","namespace":"p_specific_v1.o_section_v1.o_trend_v1"},"variants":[{"id":"control","weight":0},{"id":"challenger","weight":100,"overrides":{"rfa":{"old":"o_trend_v1","new":"o_trend_v3"}}}]}
        """
      And I have accepted the experiment cookie "pp_experiment_generic-rule" with value "challenger"
      And I have accepted the experiment cookie "pp_experiment_specific-rule" with value "challenger"
      And a registered RFA "p_specific_v1":
        """
        function(context, partials) { return partials.include("o_section_v1"); }
        """
      And a registered RFA "o_section_v1":
        """
        function(context, partials) { return partials.include("o_trend_v1", context); }
        """
      And a registered RFA "o_trend_v1":
        """
        function() { return "old"; }
        """
      And a registered RFA "o_trend_v2":
        """
        function() { return "generic"; }
        """
      And a registered RFA "o_trend_v3":
        """
        function() { return "specific"; }
        """
      When I request GET /specific.html
      Then the response should contain "specific"
      And the response should not contain "generic"
