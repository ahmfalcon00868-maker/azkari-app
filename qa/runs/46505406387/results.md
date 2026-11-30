# QA run

run_id: 46505406387
request: r6-onboarding-native
scenario: onboarding
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 21 / failed 0

| # | action | ok | detail | artifacts |
|---|--------|----|--------|-----------|
| 1 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 2 | sleep | OK | slept 7000ms |  |
| 3 | dump | OK | ui/01_welcome.xml (18 nodes) | shots/03_01_welcome.png |
| 4 | tap_text | OK | tap 'متابعة' @ (540,1790) |  |
| 5 | sleep | OK | slept 3000ms |  |
| 6 | dump | OK | ui/02_step2.xml (14 nodes) | shots/06_02_step2.png |
| 7 | assert_nodes | OK | 14 nodes ≥ 5 |  |
| 8 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'متابعة' (text/desc) | logcat/fail_08_tap_text.txt, shots/08_tap_text_FAIL.png |
| 9 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'تمكين' (text/desc) | logcat/fail_09_tap_text.txt, shots/09_tap_text_FAIL.png |
| 10 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'السماح' (text/desc) | logcat/fail_10_tap_text.txt, shots/10_tap_text_FAIL.png |
| 11 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'لاحقًا' (text/desc) | logcat/fail_11_tap_text.txt, shots/11_tap_text_FAIL.png |
| 12 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text/desc) | logcat/fail_12_tap_text.txt, shots/12_tap_text_FAIL.png |
| 13 | sleep | OK | slept 2500ms |  |
| 14 | dump | OK | ui/03_after_taps.xml (14 nodes) | shots/14_03_after_taps.png |
| 15 | scroll_down | OK | scroll_down (1080x2400) |  |
| 16 | sleep | OK | slept 1500ms |  |
| 17 | dump | OK | ui/04_after_scroll.xml (14 nodes) | shots/17_04_after_scroll.png |
| 18 | swipe | OK | swipe |  |
| 19 | sleep | OK | slept 1500ms |  |
| 20 | dump | OK | ui/05_after_swipe_back.xml (14 nodes) | shots/20_05_after_swipe_back.png |
| 21 | logcat_mark | OK | logcat/onboarding.txt |  |
