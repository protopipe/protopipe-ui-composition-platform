# 0025 — Compose independent experiment overrides

## Status

Proposed for implementation.

## Context

Independent teams publish immutable replacement RFAs. Storybook Labs provide
ordinary Experiment configurations for the Composer. A Page can contain
component instances targeted by several independently assigned experiments.

## Decision

The Composer evaluates applicable experiments before rendering and retains
their assignments independently. Overrides for distinct targets can take
effect in the same Page response. When several rules match a target, the
more specific rule takes precedence over a generic rule. The Composer uses
the Page route and the component instance namespace for matching.

Replacement artifacts implement the existing render ABI. The component
identity used for matching comes from the original include. The selected
artifact supplies the replacement render implementation. Consent and default
behavior continue to follow ADRs 0008 and 0009.

## Consequences

The Composer must resolve precedence consistently across instances.
Configuration providers can author and publish experiments independently.
An activation protocol across Composer instances is deferred.
