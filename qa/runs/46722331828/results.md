# QA run

run_id: 46722331828
request: manual
scenario: r18z-habits-sleep
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 113 · pass 113 · fail 0 · blocked 0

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
| 24 | tap_text | **PASS** | tap 'أذكار النوم' @ (529,770) |  |
| 25 | sleep | **PASS** | slept 2500ms |  |
| 26 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 27 | sleep | **PASS** | slept 800ms |  |
| 28 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 29 | logcat_mark | **PASS** | logcat/reader_open.txt |  |
| 30 | tap_xy | **PASS** | tap (360,978) |  |
| 31 | sleep | **PASS** | slept 120ms |  |
| 32 | tap_xy | **PASS** | tap (360,978) |  |
| 33 | sleep | **PASS** | slept 120ms |  |
| 34 | tap_xy | **PASS** | tap (360,978) |  |
| 35 | sleep | **PASS** | slept 120ms |  |
| 36 | swipe | **PASS** | swipe |  |
| 37 | sleep | **PASS** | slept 350ms |  |
| 38 | tap_xy | **PASS** | tap (360,1159) |  |
| 39 | sleep | **PASS** | slept 120ms |  |
| 40 | swipe | **PASS** | swipe |  |
| 41 | sleep | **PASS** | slept 350ms |  |
| 42 | tap_xy | **PASS** | tap (360,1405) |  |
| 43 | sleep | **PASS** | slept 120ms |  |
| 44 | swipe | **PASS** | swipe |  |
| 45 | sleep | **PASS** | slept 350ms |  |
| 46 | swipe | **PASS** | swipe |  |
| 47 | sleep | **PASS** | slept 350ms |  |
| 48 | tap_xy | **PASS** | tap (360,1035) |  |
| 49 | sleep | **PASS** | slept 120ms |  |
| 50 | tap_xy | **PASS** | tap (360,1035) |  |
| 51 | sleep | **PASS** | slept 120ms |  |
| 52 | tap_xy | **PASS** | tap (360,1035) |  |
| 53 | sleep | **PASS** | slept 120ms |  |
| 54 | swipe | **PASS** | swipe |  |
| 55 | sleep | **PASS** | slept 350ms |  |
| 56 | tap_xy | **PASS** | tap (360,1065) |  |
| 57 | sleep | **PASS** | slept 120ms |  |
| 58 | swipe | **PASS** | swipe |  |
| 59 | sleep | **PASS** | slept 350ms |  |
| 60 | tap_xy | **PASS** | tap (360,779) |  |
| 61 | sleep | **PASS** | slept 120ms |  |
| 62 | swipe | **PASS** | swipe |  |
| 63 | sleep | **PASS** | slept 350ms |  |
| 64 | tap_xy | **PASS** | tap (360,1148) |  |
| 65 | sleep | **PASS** | slept 120ms |  |
| 66 | swipe | **PASS** | swipe |  |
| 67 | sleep | **PASS** | slept 350ms |  |
| 68 | swipe | **PASS** | swipe |  |
| 69 | sleep | **PASS** | slept 350ms |  |
| 70 | swipe | **PASS** | swipe |  |
| 71 | sleep | **PASS** | slept 350ms |  |
| 72 | swipe | **PASS** | swipe |  |
| 73 | sleep | **PASS** | slept 350ms |  |
| 74 | swipe | **PASS** | swipe |  |
| 75 | sleep | **PASS** | slept 350ms |  |
| 76 | swipe | **PASS** | swipe |  |
| 77 | sleep | **PASS** | slept 350ms |  |
| 78 | swipe | **PASS** | swipe |  |
| 79 | sleep | **PASS** | slept 350ms |  |
| 80 | swipe | **PASS** | swipe |  |
| 81 | sleep | **PASS** | slept 350ms |  |
| 82 | swipe | **PASS** | swipe |  |
| 83 | sleep | **PASS** | slept 350ms |  |
| 84 | swipe | **PASS** | swipe |  |
| 85 | sleep | **PASS** | slept 350ms |  |
| 86 | swipe | **PASS** | swipe |  |
| 87 | sleep | **PASS** | slept 350ms |  |
| 88 | swipe | **PASS** | swipe |  |
| 89 | sleep | **PASS** | slept 350ms |  |
| 90 | swipe | **PASS** | swipe |  |
| 91 | sleep | **PASS** | slept 350ms |  |
| 92 | swipe | **PASS** | swipe |  |
| 93 | sleep | **PASS** | slept 350ms |  |
| 94 | swipe | **PASS** | swipe |  |
| 95 | sleep | **PASS** | slept 350ms |  |
| 96 | swipe | **PASS** | swipe |  |
| 97 | sleep | **PASS** | slept 350ms |  |
| 98 | swipe | **PASS** | swipe |  |
| 99 | sleep | **PASS** | slept 350ms |  |
| 100 | swipe | **PASS** | swipe |  |
| 101 | sleep | **PASS** | slept 350ms |  |
| 102 | swipe | **PASS** | swipe |  |
| 103 | sleep | **PASS** | slept 350ms |  |
| 104 | tap_xy | **PASS** | tap (360,120) |  |
| 105 | sleep | **PASS** | slept 800ms |  |
| 106 | tap_xy | **PASS** | tap (360,120) |  |
| 107 | sleep | **PASS** | slept 500ms |  |
| 108 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 109 | logcat_mark | **PASS** | logcat/after.txt |  |
| 110 | dump | **PASS** | ui/zz_after_reader.xml (28 nodes) |  |
| 111 | shot | **PASS** | shots/zz_after_reader.png |  |
| 112 | assert_no_crash | **PASS** | no crash ✓ |  |
| 113 | logcat_mark | **PASS** | logcat/final.txt |  |
