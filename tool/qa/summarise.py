#!/usr/bin/env python3
"""يحوّل summary.json إلى results.md مقروء (جدول خطوات + إخفاقات)."""
from __future__ import annotations

import json
import os
import sys


def main(argv: list[str]) -> int:
    out = argv[0] if argv else "qa/runs/unknown"
    path = os.path.join(out, "summary.json")
    lines = [
        "# QA run",
        "",
        f"run_id: {os.environ.get('GITHUB_RUN_ID', '?')}",
        f"request: {os.environ.get('REQUEST_ID', '?')}",
        f"scenario: {os.environ.get('SCENARIO', '?')}",
        f"api: {os.environ.get('API', '?')}",
        f"source build_apk run: {os.environ.get('SOURCE_RUN', '?')}",
        f"apk sha256: {os.environ.get('APK_SHA', '?')}",
        "",
    ]
    if not os.path.exists(path):
        lines.append("no summary.json — التشغيل لم يصل إلى السيناريو (فشل إقلاع/تثبيت).")
        print("\n".join(lines))
        with open(os.path.join(out, "results.md"), "w", encoding="utf-8") as handle:
            handle.write("\n".join(lines) + "\n")
        return 0

    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)

    lines.append(
        f"**result: {'PASS' if data['passed'] else 'FAIL'}** — "
        f"steps {data['steps_total']} / failed {data['steps_failed']}"
    )
    lines += ["", "| # | action | ok | detail | artifacts |", "|---|--------|----|--------|-----------|"]
    for step in data["steps"]:
        detail = (step["detail"] or "").replace("|", "/")[:120]
        arts = ", ".join(step.get("artifacts") or [])[:160]
        lines.append(
            f"| {step['i']} | {step['action']} | {'OK' if step['ok'] else 'FAIL'} "
            f"| {detail} | {arts} |"
        )
    if data["failures"]:
        lines += ["", "## Failures"]
        for failure in data["failures"]:
            lines.append(f"- **{failure['i']} {failure['action']}**: {failure['detail']}")

    text = "\n".join(lines) + "\n"
    print(text)
    with open(os.path.join(out, "results.md"), "w", encoding="utf-8") as handle:
        handle.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
