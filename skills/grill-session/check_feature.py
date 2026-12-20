#!/usr/bin/env python3
"""Validate a Grill feature's story, rules, and examples."""

from __future__ import annotations

import re
import sys
from pathlib import Path

from gherkin import Parser


def validate(path: Path) -> list[str]:
    errors: list[str] = []
    try:
        document = Parser().parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        return [f"{path}: cannot parse feature: {exc}"]

    feature = document.get("feature")
    if feature is None:
        return [f"{path}: no Feature found"]

    story = " ".join(feature.get("description", "").split())
    if not re.fullmatch(
        r"As an? .+?\bI want to .+?\bin order to .+", story, re.IGNORECASE
    ):
        errors.append(f"{path}: expected As a <role>, I want to <action> in order to <outcome>")

    rules = []
    for child in feature.get("children", []):
        if "rule" in child:
            rules.append(child["rule"])
        elif "scenario" in child:
            scenario = child["scenario"]
            errors.append(
                f"{path}:{scenario.get('location', {}).get('line', '?')}: "
                f"orphan {scenario.get('keyword', 'Scenario')} '{scenario.get('name', '')}' "
                "must be inside a Rule"
            )

    if not rules:
        errors.append(f"{path}: feature must contain at least one Rule")

    for rule in rules:
        examples = [c["scenario"] for c in rule.get("children", []) if "scenario" in c]
        if not examples:
            errors.append(
                f"{path}:{rule.get('location', {}).get('line', '?')}: "
                f"Rule '{rule.get('name', '')}' needs an Example with Given, When, and Then"
            )
        for example in examples:
            line = example.get("location", {}).get("line", "?")
            label = f"{path}:{line}: {example.get('keyword', 'Scenario')} '{example.get('name', '')}'"
            if example.get("keyword", "").lower() != "example":
                errors.append(f"{label}: use 'Example' under a Rule")
            keywords = {step.get("keyword", "").strip().lower() for step in example.get("steps", [])}
            missing = [word for word in ("given", "when", "then") if word not in keywords]
            if missing:
                errors.append(f"{label}: missing " + ", ".join(missing) + " step(s)")

    return errors


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(f"Usage: {Path(argv[0]).name} FEATURE.feature", file=sys.stderr)
        return 2
    errors = validate(Path(argv[1]))
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print(f"OK: {argv[1]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
