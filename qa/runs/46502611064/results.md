# QA run

run_id: 46502611064
request: r3-smoke
scenario: smoke
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 32 / failed 0

| # | action | ok | detail | artifacts |
|---|--------|----|--------|-----------|
| 1 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 2 | sleep | OK | slept 7000ms |  |
| 3 | assert_running | OK | com.flc.azkari pid=3535 |  |
| 4 | assert_nodes | OK | 18 nodes ≥ 6 |  |
| 5 | dump | OK | ui/01_home.xml (18 nodes) | shots/05_01_home.png |
| 6 | logcat_mark | OK | logcat/after_launch.txt |  |
| 7 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text) | logcat/fail_07_tap_text.txt, shots/07_tap_text_FAIL.png |
| 8 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'Skip' (text) | logcat/fail_08_tap_text.txt, shots/08_tap_text_FAIL.png |
| 9 | sleep | OK | slept 1500ms |  |
| 10 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'الأذكار' (text) | logcat/fail_10_tap_text.txt, shots/10_tap_text_FAIL.png |
| 11 | sleep | OK | slept 2500ms |  |
| 12 | dump | OK | ui/02_azkar.xml (18 nodes) | shots/12_02_azkar.png |
| 13 | scroll_down | OK | scroll_down (1080x2400) |  |
| 14 | sleep | OK | slept 1200ms |  |
| 15 | dump | OK | ui/03_azkar_scrolled.xml (18 nodes) | shots/15_03_azkar_scrolled.png |
| 16 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'السبحة' (text) | logcat/fail_16_tap_text.txt, shots/16_tap_text_FAIL.png |
| 17 | sleep | OK | slept 2500ms |  |
| 18 | dump | OK | ui/04_tasbih.xml (18 nodes) | shots/18_04_tasbih.png |
| 19 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'المزيد' (text) | logcat/fail_19_tap_text.txt, shots/19_tap_text_FAIL.png |
| 20 | sleep | OK | slept 2500ms |  |
| 21 | dump | OK | ui/05_more.xml (18 nodes) | shots/21_05_more.png |
| 22 | back | OK | back |  |
| 23 | sleep | OK | slept 1500ms |  |
| 24 | dump | OK | ui/06_after_back.xml (31 nodes) | shots/24_06_after_back.png |
| 25 | force_stop | OK | stopped com.flc.azkari |  |
| 26 | logcat_mark | OK | logcat/after_force_stop.txt |  |
| 27 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 28 | sleep | OK | slept 7000ms |  |
| 29 | assert_running | OK | com.flc.azkari pid=7299 |  |
| 30 | assert_nodes | OK | 18 nodes ≥ 6 |  |
| 31 | dump | OK | ui/07_relaunch.xml (18 nodes) | shots/31_07_relaunch.png |
| 32 | logcat_mark | OK | logcat/final.txt |  |
