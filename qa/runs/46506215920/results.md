# QA run

run_id: 46506215920
request: r7-onboarding2
scenario: onboarding2
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 30 / failed 0

| # | action | ok | detail | artifacts |
|---|--------|----|--------|-----------|
| 1 | launch | OK | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanh |  |
| 2 | sleep | OK | slept 7000ms |  |
| 3 | tap_text | OK | tap 'متابعة' @ (540,1790) |  |
| 4 | sleep | OK | slept 2500ms |  |
| 5 | dump | OK | ui/01_reminder_style.xml (14 nodes) | shots/05_01_reminder_style.png |
| 6 | tap_text | OK | tap 'مركز الإشعارات' @ (540,495) |  |
| 7 | sleep | OK | slept 2500ms |  |
| 8 | dump | OK | ui/02_frequency_dialog.xml (20 nodes) | shots/08_02_frequency_dialog.png |
| 9 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'حفظ' (text/desc) | logcat/fail_09_tap_text.txt, shots/09_tap_text_FAIL.png |
| 10 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'تم' (text/desc) | logcat/fail_10_tap_text.txt, shots/10_tap_text_FAIL.png |
| 11 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'متابعة' (text/desc) | logcat/fail_11_tap_text.txt, shots/11_tap_text_FAIL.png |
| 12 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'موافق' (text/desc) | logcat/fail_12_tap_text.txt, shots/12_tap_text_FAIL.png |
| 13 | sleep | OK | slept 2500ms |  |
| 14 | dump | OK | ui/03_after_dialog.xml (20 nodes) | shots/14_03_after_dialog.png |
| 15 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'الرئيسية' (text/desc) | logcat/fail_15_tap_text.txt, shots/15_tap_text_FAIL.png |
| 16 | sleep | OK | slept 2500ms |  |
| 17 | dump | OK | ui/04_home.xml (20 nodes) | shots/17_04_home.png |
| 18 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'الأذكار' (text/desc) | logcat/fail_18_tap_text.txt, shots/18_tap_text_FAIL.png |
| 19 | sleep | OK | slept 2500ms |  |
| 20 | dump | OK | ui/05_azkar.xml (20 nodes) | shots/20_05_azkar.png |
| 21 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'السبحة' (text/desc) | logcat/fail_21_tap_text.txt, shots/21_tap_text_FAIL.png |
| 22 | sleep | OK | slept 2500ms |  |
| 23 | dump | OK | ui/06_tasbih.xml (20 nodes) | shots/23_06_tasbih.png |
| 24 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'القرآن' (text/desc) | logcat/fail_24_tap_text.txt, shots/24_tap_text_FAIL.png |
| 25 | sleep | OK | slept 2500ms |  |
| 26 | dump | OK | ui/07_quran.xml (20 nodes) | shots/26_07_quran.png |
| 27 | tap_text | OK | (optional) LookupError: لا عنصر يحتوي 'المزيد' (text/desc) | logcat/fail_27_tap_text.txt, shots/27_tap_text_FAIL.png |
| 28 | sleep | OK | slept 2500ms |  |
| 29 | dump | OK | ui/08_more.xml (20 nodes) | shots/29_08_more.png |
| 30 | logcat_mark | OK | logcat/navigation.txt |  |
