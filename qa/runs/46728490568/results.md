# QA run

run_id: 46728490568
request: manual
scenario: r18t-tap-method-test
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 51 · pass 51 · fail 0 · blocked 0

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
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1054) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=ba7db27f33406220) |  |
| 15 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 16 | sleep | **PASS** | slept 2500ms |  |
| 17 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 18 | sleep | **PASS** | slept 800ms |  |
| 19 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 20 | sleep | **PASS** | slept 400ms |  |
| 21 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 22 | sleep | **PASS** | slept 400ms |  |
| 23 | tap_text | **PASS** | tap 'أذكار النوم' @ (529,770) |  |
| 24 | sleep | **PASS** | slept 2500ms |  |
| 25 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 26 | sleep | **PASS** | slept 1200ms |  |
| 27 | dump | **PASS** | ui/t_A_before.xml (28 nodes) |  |
| 28 | shot | **PASS** | shots/t_A_before.png |  |
| 29 | tap_xy | **PASS** | tap (360,978) |  |
| 30 | sleep | **PASS** | slept 300ms |  |
| 31 | tap_xy | **PASS** | tap (360,978) |  |
| 32 | sleep | **PASS** | slept 300ms |  |
| 33 | tap_xy | **PASS** | tap (360,978) |  |
| 34 | sleep | **PASS** | slept 1200ms |  |
| 35 | dump | **PASS** | ui/t_B_after_card1.xml (28 nodes) |  |
| 36 | shot | **PASS** | shots/t_B_after_card1.png |  |
| 37 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 38 | tap_regex | **PASS** | tap '2 / 7 / ﴿اللّه لا إلٰه إلّا هو الحيّ الق' @ (360,1307) |  |
| 39 | sleep | **PASS** | slept 1200ms |  |
| 40 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 41 | dump | **PASS** | ui/t_C_after_card2.xml (28 nodes) |  |
| 42 | tap_regex | **PASS** | (optional) LookupError: لا عنصر يطابق النمط '^3 / 7' | logcat/fail_42_tap_regex.txt, shots/42_tap_regex_FAIL.png |
| 43 | sleep | **PASS** | slept 1200ms |  |
| 44 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 45 | dump | **PASS** | ui/t_D_after_card3.xml (28 nodes) |  |
| 46 | tap_xy | **PASS** | tap (360,1159) |  |
| 47 | sleep | **PASS** | slept 1000ms |  |
| 48 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 49 | dump | **PASS** | ui/t_E_after_coord.xml (28 nodes) |  |
| 50 | assert_no_crash | **PASS** | no crash ✓ |  |
| 51 | logcat_mark | **PASS** | logcat/final.txt |  |
