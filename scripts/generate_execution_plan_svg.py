#!/usr/bin/env python3
"""Generate a Graphviz DOT/SVG diagram from PostgreSQL EXPLAIN (FORMAT JSON) output."""

from __future__ import annotations

import argparse
import html
import json
import subprocess
from pathlib import Path


def build_label(plan_node: dict) -> str:
    node_type = plan_node.get("Node Type", "Unknown")
    startup = plan_node.get("Startup Cost")
    total = plan_node.get("Total Cost")
    actual_rows = plan_node.get("Actual Rows")
    actual_time = plan_node.get("Actual Total Time")

    details: list[str] = [f"<b>{html.escape(str(node_type))}</b>"]

    if startup is not None and total is not None:
        details.append(f"Cost: {startup}..{total}")
    if actual_rows is not None:
        details.append(f"Rows: {actual_rows}")
    if actual_time is not None:
        details.append(f"Actual Time: {actual_time} ms")

    relation = plan_node.get("Relation Name")
    if relation:
        details.append(f"Relation: {html.escape(str(relation))}")

    index_name = plan_node.get("Index Name")
    if index_name:
        details.append(f"Index: {html.escape(str(index_name))}")

    return "<" + "<br/>".join(details) + ">"


def walk_plan(plan_node: dict, dot_lines: list[str], parent_id: str | None, counter: list[int]) -> None:
    node_id = f"n{counter[0]}"
    counter[0] += 1

    dot_lines.append(
        f'  {node_id} [shape=box style="rounded,filled" fillcolor="#f3f7ff" color="#335c99" label={build_label(plan_node)}];'
    )

    if parent_id:
        dot_lines.append(f"  {parent_id} -> {node_id};")

    for child in plan_node.get("Plans", []):
        walk_plan(child, dot_lines, node_id, counter)


def plan_to_dot(plan_root: dict) -> str:
    dot_lines = [
        "digraph QueryPlan {",
        "  rankdir=TB;",
        '  graph [fontname="Helvetica"];',
        '  node [fontname="Helvetica" fontsize=10];',
        '  edge [fontname="Helvetica" fontsize=9 color="#4a4a4a"];',
    ]

    walk_plan(plan_root, dot_lines, None, [0])
    dot_lines.append("}")
    return "\n".join(dot_lines) + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True, help="Path to EXPLAIN JSON output file")
    parser.add_argument("--dot", required=True, help="Path to write Graphviz DOT")
    parser.add_argument("--svg", required=True, help="Path to write SVG")
    args = parser.parse_args()

    plan_json = json.loads(Path(args.input).read_text())
    plan_root = plan_json[0]["Plan"]

    dot_text = plan_to_dot(plan_root)
    Path(args.dot).write_text(dot_text)

    subprocess.run(["dot", "-Tsvg", args.dot, "-o", args.svg], check=True)


if __name__ == "__main__":
    main()
