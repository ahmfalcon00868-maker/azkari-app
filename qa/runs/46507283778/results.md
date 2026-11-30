# QA run

run_id: 46507283778
request: r8-onboarding3
scenario: onboarding3
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 29 / failed 0

| # | action | ok | detail | artifacts |
|---|--------|----|--------|-----------|
| 1 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 2 | sleep | OK | slept 8000ms |  |
| 3 | dump | OK | ui/01_welcome.xml (18 nodes) | shots/03_01_welcome.png |
| 4 | tap_text | OK | tap 'متابعة' @ (540,1790) |  |
| 5 | sleep | OK | slept 3000ms |  |
| 6 | tap_text | OK | tap 'مركز الإشعارات' @ (540,495) |  |
| 7 | sleep | OK | slept 2500ms |  |
| 8 | dump | OK | ui/02_dialog.xml (20 nodes) | shots/08_02_dialog.png |
| 9 | tap_text | OK | tap 'متوازن' @ (540,1504) |  |
| 10 | sleep | OK | slept 3000ms |  |
| 11 | dump | OK | ui/03_after_choice.xml (15 nodes) | shots/11_03_after_choice.png |
| 12 | tap_text | OK | tap 'متابعة' @ (540,1599) |  |
| 13 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'ابدأ' (text/desc) | logcat/fail_13_tap_text.txt, shots/13_tap_text_FAIL.png |
| 14 | tap_text | OK | tap 'تم' @ (262,1503) |  |
| 15 | sleep | OK | slept 3000ms |  |
| 16 | dump | OK | ui/04_main.xml (44 nodes) | shots/16_04_main.png |
| 17 | tap_text | OK | tap 'الأذكار' @ (540,2215) |  |
| 18 | sleep | OK | slept 2500ms |  |
| 19 | dump | OK | ui/05_azkar.xml (44 nodes) | shots/19_05_azkar.png |
| 20 | tap_text | OK | tap 'السبحة' @ (346,2215) |  |
| 21 | sleep | OK | slept 2500ms |  |
| 22 | dump | OK | ui/06_tasbih.xml (44 nodes) | shots/22_06_tasbih.png |
| 23 | tap_text | OK | tap 'القرآن' @ (734,2215) |  |
| 24 | sleep | OK | slept 2500ms |  |
| 25 | dump | OK | ui/07_quran.xml (44 nodes) | shots/25_07_quran.png |
| 26 | tap_text | OK | tap 'المزيد' @ (152,2215) |  |
| 27 | sleep | OK | slept 2500ms |  |
| 28 | dump | OK | ui/08_more.xml (44 nodes) | shots/28_08_more.png |
| 29 | logcat_mark | OK | logcat/full_nav.txt |  |
