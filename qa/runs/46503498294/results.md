# QA run

run_id: 46503498294
request: r4-smoke
scenario: smoke
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 39 / failed 0

| # | action | ok | detail | artifacts |
|---|--------|----|--------|-----------|
| 1 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 2 | sleep | OK | slept 7000ms |  |
| 3 | assert_running | OK | com.flc.azkari pid=3921 |  |
| 4 | assert_nodes | OK | 18 nodes ≥ 6 |  |
| 5 | dump | OK | ui/01_home.xml (18 nodes) | shots/05_01_home.png |
| 6 | logcat_mark | OK | logcat/after_launch.txt |  |
| 7 | dump | OK | ui/00_welcome.xml (18 nodes) | shots/07_00_welcome.png |
| 8 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'متابعة' (text) | logcat/fail_08_tap_text.txt, shots/08_tap_text_FAIL.png |
| 9 | sleep | OK | slept 3000ms |  |
| 10 | dump | OK | ui/00b_after_continue.xml (18 nodes) | shots/10_00b_after_continue.png |
| 11 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'متابعة' (text) | logcat/fail_11_tap_text.txt, shots/11_tap_text_FAIL.png |
| 12 | sleep | OK | slept 3000ms |  |
| 13 | dump | OK | ui/00c_after_continue2.xml (18 nodes) | shots/13_00c_after_continue2.png |
| 14 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text) | logcat/fail_14_tap_text.txt, shots/14_tap_text_FAIL.png |
| 15 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'Skip' (text) | logcat/fail_15_tap_text.txt, shots/15_tap_text_FAIL.png |
| 16 | sleep | OK | slept 1500ms |  |
| 17 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'الأذكار' (text) | logcat/fail_17_tap_text.txt, shots/17_tap_text_FAIL.png |
| 18 | sleep | OK | slept 2500ms |  |
| 19 | dump | OK | ui/02_azkar.xml (18 nodes) | shots/19_02_azkar.png |
| 20 | scroll_down | OK | scroll_down (1080x2400) |  |
| 21 | sleep | OK | slept 1200ms |  |
| 22 | dump | OK | ui/03_azkar_scrolled.xml (18 nodes) | shots/22_03_azkar_scrolled.png |
| 23 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'السبحة' (text) | logcat/fail_23_tap_text.txt, shots/23_tap_text_FAIL.png |
| 24 | sleep | OK | slept 2500ms |  |
| 25 | dump | OK | ui/04_tasbih.xml (18 nodes) | shots/25_04_tasbih.png |
| 26 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'المزيد' (text) | logcat/fail_26_tap_text.txt, shots/26_tap_text_FAIL.png |
| 27 | sleep | OK | slept 2500ms |  |
| 28 | dump | OK | ui/05_more.xml (18 nodes) | shots/28_05_more.png |
| 29 | back | OK | back |  |
| 30 | sleep | OK | slept 1500ms |  |
| 31 | dump | OK | ui/06_after_back.xml (33 nodes) | shots/31_06_after_back.png |
| 32 | force_stop | OK | stopped com.flc.azkari |  |
| 33 | logcat_mark | OK | logcat/after_force_stop.txt |  |
| 34 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 35 | sleep | OK | slept 7000ms |  |
| 36 | assert_running | OK | com.flc.azkari pid=6100 |  |
| 37 | assert_nodes | OK | 18 nodes ≥ 6 |  |
| 38 | dump | OK | ui/07_relaunch.xml (18 nodes) | shots/38_07_relaunch.png |
| 39 | logcat_mark | OK | logcat/final.txt |  |
