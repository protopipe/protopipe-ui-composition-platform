use super::interaction::validate_actions;
use serde_json::json;

#[test]
fn accepts_named_action_with_publish_channel() {
    assert!(validate_actions(&json!({
        "actions": { "submit": { "publish": "orders.created" } }
    }))
    .is_ok());
}

#[test]
fn accepts_named_action_with_consume_channel() {
    assert!(validate_actions(&json!({
        "actions": { "status": { "consume": "orders.status" } }
    }))
    .is_ok());
}

#[test]
fn accepts_named_action_with_both_channels_and_extra_properties() {
    assert!(validate_actions(&json!({
        "actions": {
            "submit": {
                "publish": "orders.created",
                "consume": "orders.status",
                "label": "Submit"
            }
        },
        "version": 1
    }))
    .is_ok());
}

#[test]
fn rejects_non_object_interaction_shapes() {
    for value in [json!(null), json!("actions"), json!([]), json!({}), json!({"actions": []})] {
        assert!(validate_actions(&value).is_err(), "accepted {value}");
    }
}

#[test]
fn rejects_empty_or_blank_action_names() {
    for value in [json!({"actions": {}}), json!({"actions": {"  ": {"publish": "orders.created"}}})] {
        assert!(validate_actions(&value).is_err(), "accepted {value}");
    }
}

#[test]
fn rejects_invalid_second_action() {
    let value = json!({
        "actions": {
            "submit": { "publish": "orders.created" },
            "status": { "consume": " " }
        }
    });

    assert!(validate_actions(&value).is_err());
}

#[test]
fn rejects_actions_with_missing_or_non_string_channels() {
    for action in [json!({}), json!({"publish": "orders.created", "consume": 7}), json!({"publish": "  "})] {
        let value = json!({"actions": {"submit": action}});
        assert!(validate_actions(&value).is_err(), "accepted {value}");
    }
}
