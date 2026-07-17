#!/usr/bin/env python3
"""Generate a readable Markdown report from the deep-research JSON results."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

import yaml


ROOT = Path(__file__).resolve().parent
FIELDS_PATH = ROOT / "fields.yaml"
RESULTS_DIR = ROOT / "results"
REPORT_PATH = ROOT / "report.md"


def heading(text: str) -> str:
    words = text.replace("_", " ").strip()
    words = re.sub(r"(?<=[a-z])(?=[A-Z])", " ", words)
    titled = words.title()
    return (
        titled.replace("Gpt56", "GPT-5.6")
        .replace("Gpt 5.6", "GPT-5.6")
        .replace("Closed Loop", "Closed-Loop")
        .replace("Evidence Based", "Evidence-Based")
    )


def is_uncertain(value: Any) -> bool:
    if isinstance(value, str):
        return "[uncertain]" in value.lower()
    if isinstance(value, list):
        return any(is_uncertain(item) for item in value)
    if isinstance(value, dict):
        return any(is_uncertain(item) for item in value.values())
    return False


def is_entirely_uncertain(value: Any) -> bool:
    if isinstance(value, str):
        return "[uncertain]" in value.lower()
    if isinstance(value, list):
        return bool(value) and all(is_entirely_uncertain(item) for item in value)
    if isinstance(value, dict):
        usable = [item for key, item in value.items() if key != "uncertain"]
        return bool(usable) and all(is_entirely_uncertain(item) for item in usable)
    return False


def render_value(value: Any, depth: int = 0) -> str:
    if value is None:
        return ""
    if isinstance(value, bool):
        return "Yes" if value else "No"
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, str):
        return value.strip()
    if isinstance(value, list):
        rendered = []
        for item in value:
            if is_uncertain(item):
                continue
            body = render_value(item, depth + 1)
            if not body:
                continue
            if "\n" in body:
                body = body.replace("\n", "\n  ")
            rendered.append(f"- {body}")
        return "\n".join(rendered)
    if isinstance(value, dict):
        rendered = []
        for key, item in value.items():
            if key == "uncertain" or is_entirely_uncertain(item):
                continue
            body = render_value(item, depth + 1)
            if not body:
                continue
            label = heading(str(key))
            if isinstance(item, (dict, list)):
                rendered.append(f"**{label}**\n\n{body}")
            else:
                rendered.append(f"**{label}:** {body}")
        return "\n\n".join(rendered)
    return str(value)


def normalize_result(payload: Any) -> dict[str, Any]:
    if isinstance(payload, list):
        if len(payload) != 1 or not isinstance(payload[0], dict):
            raise ValueError("Expected one research object per JSON file")
        payload = payload[0]
    if not isinstance(payload, dict):
        raise ValueError("Expected a JSON object")
    for wrapper in ("result", "research", "item"):
        if wrapper in payload and isinstance(payload[wrapper], dict):
            payload = payload[wrapper]
    return payload


def item_title(result: dict[str, Any], fallback: str) -> str:
    for key in ("name", "title", "item_name"):
        value = result.get(key)
        if isinstance(value, str) and value.strip():
            return value.strip()
    return heading(re.sub(r"[_-]+", " ", fallback))


def main() -> None:
    schema = yaml.safe_load(FIELDS_PATH.read_text())
    ordered_fields = [
        field["name"]
        for category in schema.get("field_categories", [])
        for field in category.get("fields", [])
    ]
    field_categories = {
        field["name"]: category["category"]
        for category in schema.get("field_categories", [])
        for field in category.get("fields", [])
    }

    result_paths = sorted(RESULTS_DIR.glob("*.json"))
    if not result_paths:
        raise SystemExit(f"No JSON research results found in {RESULTS_DIR}")

    results: list[tuple[str, dict[str, Any]]] = []
    for path in result_paths:
        payload = normalize_result(json.loads(path.read_text()))
        results.append((item_title(payload, path.stem), payload))

    lines = [
        "# LifeCompass OpenAI Build Week 2026 Winning Strategy",
        "",
        "Deep-research synthesis covering behavioral evidence, competitive whitespace, "
        "GPT-5.6 architecture, safety, and competition execution.",
        "",
        "## Contents",
        "",
    ]
    for title, _ in results:
        anchor = re.sub(r"[^a-z0-9 -]", "", title.lower()).replace(" ", "-")
        lines.append(f"- [{title}](#{anchor})")

    for title, result in results:
        lines.extend(["", f"## {title}", ""])
        previous_category = None
        rendered_names: set[str] = set()

        for name in ordered_fields:
            value = result.get(name)
            if (
                value in (None, "", [], {})
                or is_entirely_uncertain(value)
            ):
                continue
            category = field_categories.get(name)
            if category != previous_category:
                lines.extend([f"### {category}", ""])
                previous_category = category
            lines.extend([f"#### {heading(name)}", "", render_value(value), ""])
            rendered_names.add(name)

        extras = {
            key: value
            for key, value in result.items()
            if key not in rendered_names
            and key not in {"uncertain", "name", "title", "item_name"}
            and value not in (None, "", [], {})
            and not is_entirely_uncertain(value)
        }
        if extras:
            lines.extend(["### Additional Findings", ""])
            for key, value in extras.items():
                lines.extend([f"#### {heading(key)}", "", render_value(value), ""])

    REPORT_PATH.write_text("\n".join(lines).rstrip() + "\n")
    print(REPORT_PATH)


if __name__ == "__main__":
    main()
