# QA run

run_id: 46746608721
request: manual
scenario: r18q-wakeup-nohabit
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 116 · pass 116 · fail 0 · blocked 0

| # | action | status | detail | evidence |
|---|--------|--------|--------|----------|
| 1 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 2 | sleep | **PASS** | slept 9000ms |  |
| 3 | tap_text | **PASS** | tap 'متابعة' @ (360,1225) |  |
| 4 | sleep | **PASS** | slept 3000ms |  |
| 5 | tap_text | **PASS** | tap 'مركز الإشعارات' @ (360,328) |  |
| 6 | sleep | **PASS** | slept 2500ms |  |
| 7 | tap_text | **PASS** | tap 'متوازن' @ (360,1007) |  |
| 8 | sleep | **PASS** | slept 2500ms |  |
| 9 | tap_text | **PASS** | tap 'متابعة' @ (360,1104) |  |
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1096) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=ba7db27f33406220) |  |
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 17 | sleep | **PASS** | slept 2500ms |  |
| 18 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 19 | sleep | **PASS** | slept 800ms |  |
| 20 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 21 | sleep | **PASS** | slept 400ms |  |
| 22 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 23 | sleep | **PASS** | slept 400ms |  |
| 24 | tap_text | **PASS** | tap 'أذكار الاستيقاظ' @ (191,770) |  |
| 25 | sleep | **PASS** | slept 2500ms |  |
| 26 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 27 | sleep | **PASS** | slept 1200ms |  |
| 28 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 29 | logcat_mark | **PASS** | logcat/reader_open.txt |  |
| 30 | sleep | **PASS** | slept 1200ms |  |
| 31 | tap_xy | **PASS** | tap (360,660) |  |
| 32 | sleep | **PASS** | slept 120ms |  |
| 33 | tap_xy | **PASS** | tap (360,690) |  |
| 34 | sleep | **PASS** | slept 120ms |  |
| 35 | tap_xy | **PASS** | tap (360,720) |  |
| 36 | sleep | **PASS** | slept 120ms |  |
| 37 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_37_tap_text.txt, shots/37_tap_text_FAIL.png |
| 38 | sleep | **PASS** | slept 400ms |  |
| 39 | swipe | **PASS** | swipe |  |
| 40 | sleep | **PASS** | slept 1200ms |  |
| 41 | swipe | **PASS** | swipe |  |
| 42 | sleep | **PASS** | slept 1200ms |  |
| 43 | tap_xy | **PASS** | tap (360,562) |  |
| 44 | sleep | **PASS** | slept 120ms |  |
| 45 | tap_xy | **PASS** | tap (360,592) |  |
| 46 | sleep | **PASS** | slept 120ms |  |
| 47 | tap_xy | **PASS** | tap (360,622) |  |
| 48 | sleep | **PASS** | slept 120ms |  |
| 49 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_49_tap_text.txt, shots/49_tap_text_FAIL.png |
| 50 | sleep | **PASS** | slept 400ms |  |
| 51 | swipe | **PASS** | swipe |  |
| 52 | sleep | **PASS** | slept 1200ms |  |
| 53 | swipe | **PASS** | swipe |  |
| 54 | sleep | **PASS** | slept 1200ms |  |
| 55 | swipe | **PASS** | swipe |  |
| 56 | sleep | **PASS** | slept 1200ms |  |
| 57 | swipe | **PASS** | swipe |  |
| 58 | sleep | **PASS** | slept 1200ms |  |
| 59 | swipe | **PASS** | swipe |  |
| 60 | sleep | **PASS** | slept 1200ms |  |
| 61 | swipe | **PASS** | swipe |  |
| 62 | sleep | **PASS** | slept 1200ms |  |
| 63 | swipe | **PASS** | swipe |  |
| 64 | sleep | **PASS** | slept 1200ms |  |
| 65 | tap_xy | **PASS** | tap (360,1118) |  |
| 66 | sleep | **PASS** | slept 120ms |  |
| 67 | tap_xy | **PASS** | tap (360,1148) |  |
| 68 | sleep | **PASS** | slept 120ms |  |
| 69 | tap_xy | **PASS** | tap (360,1178) |  |
| 70 | sleep | **PASS** | slept 120ms |  |
| 71 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_71_tap_text.txt, shots/71_tap_text_FAIL.png |
| 72 | sleep | **PASS** | slept 400ms |  |
| 73 | sleep | **PASS** | slept 1500ms |  |
| 74 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 75 | logcat_mark | **PASS** | logcat/after_complete.txt |  |
| 76 | dump | **PASS** | ui/zz_reader_done.xml (28 nodes) |  |
| 77 | shot | **PASS** | shots/zz_reader_done.png |  |
| 78 | tap_xy | **PASS** | tap (360,120) |  |
| 79 | sleep | **PASS** | slept 600ms |  |
| 80 | tap_xy | **PASS** | tap (360,120) |  |
| 81 | sleep | **PASS** | slept 800ms |  |
| 82 | tap_xy | **PASS** | tap (360,1148) |  |
| 83 | sleep | **PASS** | slept 250ms |  |
| 84 | tap_xy | **PASS** | tap (360,1148) |  |
| 85 | sleep | **PASS** | slept 250ms |  |
| 86 | tap_xy | **PASS** | tap (360,1148) |  |
| 87 | sleep | **PASS** | slept 250ms |  |
| 88 | tap_xy | **PASS** | tap (360,1148) |  |
| 89 | sleep | **PASS** | slept 250ms |  |
| 90 | tap_xy | **PASS** | tap (360,1148) |  |
| 91 | sleep | **PASS** | slept 250ms |  |
| 92 | sleep | **PASS** | slept 1200ms |  |
| 93 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 94 | logcat_mark | **PASS** | logcat/after_extra_taps.txt |  |
| 95 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 96 | sleep | **PASS** | slept 1500ms |  |
| 97 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 98 | sleep | **PASS** | slept 9000ms |  |
| 99 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 100 | sleep | **PASS** | slept 1500ms |  |
| 101 | dump | **PASS** | ui/zz_home_after_restart.xml (38 nodes) |  |
| 102 | shot | **PASS** | shots/zz_home_after_restart.png |  |
| 103 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 104 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 105 | sleep | **PASS** | slept 2000ms |  |
| 106 | dismiss_tips | **PASS** | no tips |  |
| 107 | sleep | **PASS** | slept 600ms |  |
| 108 | tap_text | **PASS** | tap 'أذكار الاستيقاظ' @ (191,770) |  |
| 109 | sleep | **PASS** | slept 2500ms |  |
| 110 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 111 | sleep | **PASS** | slept 1200ms |  |
| 112 | dump | **PASS** | ui/zz_reader_after_restart.xml (31 nodes) |  |
| 113 | shot | **PASS** | shots/zz_reader_after_restart.png |  |
| 114 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 115 | assert_no_crash | **PASS** | no crash ✓ |  |
| 116 | logcat_mark | **PASS** | logcat/final.txt |  |
