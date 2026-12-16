#!/usr/bin/env python3
"""يقرأ طلب تشغيل QA ويطبعه بصيغة KEY=VALUE لـ $GITHUB_ENV.

استخدام:
    python3 tool/qa/request.py qa/trigger/request.json     # تشغيل بدفع ملف طلب
    python3 tool/qa/request.py --scenario smoke --api 34   # تشغيل يدوي
"""
from __future__ import annotations

import json
import sys


def emit(scenario: str, api: str, source_run: str, evidence: bool, request_id: str,
         network: str = "off", screen: str = "small") -> None:
    print(f"SCENARIO={scenario or 'smoke'}")
    print(f"API={api or '34'}")
    print(f"SOURCE_RUN={source_run or ''}")
    print(f"COMMIT_EVIDENCE={'true' if evidence else 'false'}")
    print(f"REQUEST_ID={request_id or 'manual'}")
    # off = عزل الشبكة قبل التثبيت (لا تُنشأ هويات/بيانات على Supabase الحقيقي)
    print(f"NETWORK={network or 'off'}")
    # small = 720x1600/320dp (دليل أخف) · native = دقة الجهاز كما هي
    print(f"SCREEN={screen or 'small'}")


def main(argv: list[str]) -> int:
    if argv and argv[0].endswith(".json"):
        with open(argv[0], encoding="utf-8") as handle:
            data = json.load(handle)
        emit(
            str(data.get("scenario") or "smoke"),
            str(data.get("api_level") or 34),
            str(data.get("source_run") or ""),
            bool(data.get("commit_evidence", True)),
            str(data.get("request_id") or "push"),
            str(data.get("network") or "off"),
            str(data.get("screen") or "small"),
        )
        return 0

    opts = {"--scenario": "smoke", "--api": "34", "--source-run": ""}
    for i in range(0, len(argv) - 1, 2):
        if argv[i] in opts:
            opts[argv[i]] = argv[i + 1]
    emit(opts["--scenario"], opts["--api"], opts["--source-run"], True, "manual")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
