# QA run

run_id: 46502053597
request: r2-smoke
scenario: smoke
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: FAIL** — steps 1 / failed 1

| # | action | ok | detail | artifacts |
|---|--------|----|--------|-----------|
| 1 | launch | FAIL | RuntimeError: Starting: Intent { cmp=com.flc.azkari/.MainActivity }
Error type 3
Error: Activity class {com.flc.azkari/c | logcat/fail_01_launch.txt, shots/01_launch_FAIL.png |

## Failures
- **1 launch**: RuntimeError: Starting: Intent { cmp=com.flc.azkari/.MainActivity }
Error type 3
Error: Activity class {com.flc.azkari/com.flc.azkari.MainActivity} does not exist.
