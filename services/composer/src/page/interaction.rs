use serde_json::Value;

pub(crate) fn validate_interaction(
    page_type: &super::PageType,
    settings: Option<&Value>,
) -> Result<(), &'static str> {
    use super::PageType;
    match (page_type, settings) {
        (PageType::Rfa, Some(_)) => Err("RFA pages must not define interaction config"),
        (PageType::Ifa, None) => Err("IFA pages must define interaction config"),
        (PageType::Ifa, Some(settings)) => validate_actions(settings),
        (PageType::Rfa, None) => Ok(()),
    }
}

pub(super) fn validate_actions(interaction: &Value) -> Result<(), &'static str> {
    let actions = interaction
        .as_object()
        .and_then(|object| object.get("actions"))
        .and_then(Value::as_object)
        .ok_or("interaction.actions must be a non-empty object")?;

    if actions.is_empty() {
        return Err("interaction.actions must contain at least one action");
    }

    for (name, action) in actions {
        validate_action_name(name)?;
        validate_action(action)?;
    }

    Ok(())
}

fn validate_action_name(name: &str) -> Result<(), &'static str> {
    if name.trim().is_empty() {
        Err("interaction.actions action names must not be blank")
    } else {
        Ok(())
    }
}

fn validate_action(action: &Value) -> Result<(), &'static str> {
    let fields = action
        .as_object()
        .ok_or("interaction.actions entries must be objects")?;
    let publish = fields.get("publish");
    let consume = fields.get("consume");

    if publish.is_none() && consume.is_none() {
        return Err("interaction.actions entries must define publish or consume");
    }

    if let Some(channel) = publish {
        validate_channel(channel)?;
    }
    if let Some(channel) = consume {
        validate_channel(channel)?;
    }

    Ok(())
}

fn validate_channel(channel: &Value) -> Result<(), &'static str> {
    match channel.as_str() {
        Some(name) if !name.trim().is_empty() => Ok(()),
        _ => Err("interaction.actions publish and consume channels must be non-blank strings"),
    }
}
