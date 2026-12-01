# QA run

run_id: 46747792758
request: manual
scenario: r18q-tasbih-persist
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 52 · pass 52 · fail 0 · blocked 0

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
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | tap_tab | **PASS** | tap 'السبحة' @ (232,1460) |  |
| 17 | sleep | **PASS** | slept 2500ms |  |
| 18 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 19 | sleep | **PASS** | slept 800ms |  |
| 20 | dump | **PASS** | ui/s1_tasbih_screen.xml (36 nodes) |  |
| 21 | shot | **PASS** | shots/s1_tasbih_screen.png |  |
| 22 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 23 | probe_clickables | **PASS** | 0 unlabeled clickables:  |  |
| 24 | tap_xy | **PASS** | tap (360,900) |  |
| 25 | sleep | **PASS** | slept 700ms |  |
| 26 | tap_xy | **PASS** | tap (360,900) |  |
| 27 | sleep | **PASS** | slept 700ms |  |
| 28 | tap_xy | **PASS** | tap (360,900) |  |
| 29 | sleep | **PASS** | slept 700ms |  |
| 30 | tap_xy | **PASS** | tap (360,900) |  |
| 31 | sleep | **PASS** | slept 700ms |  |
| 32 | tap_xy | **PASS** | tap (360,900) |  |
| 33 | sleep | **PASS** | slept 700ms |  |
| 34 | dump | **PASS** | ui/s2_after_taps.xml (36 nodes) |  |
| 35 | shot | **PASS** | shots/s2_after_taps.png |  |
| 36 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 37 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 38 | sleep | **PASS** | slept 1500ms |  |
| 39 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 40 | sleep | **PASS** | slept 9000ms |  |
| 41 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 42 | sleep | **PASS** | slept 1500ms |  |
| 43 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 44 | tap_tab | **PASS** | tap 'السبحة' @ (232,1460) |  |
| 45 | sleep | **PASS** | slept 2500ms |  |
| 46 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 47 | sleep | **PASS** | slept 800ms |  |
| 48 | dump | **PASS** | ui/s3_tasbih_after_restart.xml (36 nodes) |  |
| 49 | shot | **PASS** | shots/s3_tasbih_after_restart.png |  |
| 50 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 51 | assert_no_crash | **PASS** | no crash ✓ |  |
| 52 | logcat_mark | **PASS** | logcat/final.txt |  |
