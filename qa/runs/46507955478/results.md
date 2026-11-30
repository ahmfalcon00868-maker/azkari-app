# QA run

run_id: 46507955478
request: r9-onboarding4
scenario: onboarding4
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 30 / failed 0

| # | action | ok | detail | artifacts |
|---|--------|----|--------|-----------|
| 1 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 2 | sleep | OK | slept 8000ms |  |
| 3 | tap_text | OK | tap 'متابعة' @ (540,1790) |  |
| 4 | sleep | OK | slept 3000ms |  |
| 5 | tap_text | OK | tap 'مركز الإشعارات' @ (540,495) |  |
| 6 | sleep | OK | slept 2500ms |  |
| 7 | tap_text | OK | tap 'متوازن' @ (540,1504) |  |
| 8 | sleep | OK | slept 3000ms |  |
| 9 | tap_text | OK | tap 'متابعة' @ (540,1599) |  |
| 10 | tap_text | OK | tap 'تم' @ (262,1448) |  |
| 11 | sleep | OK | slept 3500ms |  |
| 12 | dump | OK | ui/01_main_with_tour.xml (44 nodes) | shots/12_01_main_with_tour.png |
| 13 | tap_text | OK | tap 'تخطي' @ (903,2002) |  |
| 14 | sleep | OK | slept 1200ms |  |
| 15 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text/desc) | logcat/fail_15_tap_text.txt, shots/15_tap_text_FAIL.png |
| 16 | sleep | OK | slept 1500ms |  |
| 17 | dump | OK | ui/02_main_clean.xml (38 nodes) | shots/17_02_main_clean.png |
| 18 | tap_text | OK | tap 'الأذكار' @ (540,2215) |  |
| 19 | sleep | OK | slept 2500ms |  |
| 20 | dump | OK | ui/03_azkar.xml (45 nodes) | shots/20_03_azkar.png |
| 21 | tap_text | OK | tap 'السبحة' @ (346,2215) |  |
| 22 | sleep | OK | slept 2500ms |  |
| 23 | dump | OK | ui/04_tasbih.xml (45 nodes) | shots/23_04_tasbih.png |
| 24 | tap_text | OK | tap 'القرآن' @ (734,2215) |  |
| 25 | sleep | OK | slept 2500ms |  |
| 26 | dump | OK | ui/05_quran.xml (45 nodes) | shots/26_05_quran.png |
| 27 | tap_text | OK | tap 'المزيد' @ (152,2215) |  |
| 28 | sleep | OK | slept 2500ms |  |
| 29 | dump | OK | ui/06_more.xml (45 nodes) | shots/29_06_more.png |
| 30 | logcat_mark | OK | logcat/nav_after_tour.txt |  |
