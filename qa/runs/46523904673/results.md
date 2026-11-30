# QA run

run_id: 46523904673
request: r12d-favorites-persistence
scenario: r12d-favorites-persistence
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 76 · pass 76 · fail 0 · blocked 0

| # | action | status | detail | evidence |
|---|--------|--------|--------|----------|
| 1 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 2 | sleep | **PASS** | slept 9000ms |  |
| 3 | tap_text | **PASS** | tap 'متابعة' @ (540,1790) |  |
| 4 | sleep | **PASS** | slept 3000ms |  |
| 5 | tap_text | **PASS** | tap 'مركز الإشعارات' @ (540,495) |  |
| 6 | sleep | **PASS** | slept 2500ms |  |
| 7 | tap_text | **PASS** | tap 'متوازن' @ (540,1504) |  |
| 8 | sleep | **PASS** | slept 2500ms |  |
| 9 | tap_text | **PASS** | tap 'متابعة' @ (540,1599) |  |
| 10 | tap_text | **PASS** | tap 'تم' @ (262,1558) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1200ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 15 | tap_tab | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 16 | sleep | **PASS** | slept 2500ms |  |
| 17 | dismiss_tips | **PASS** | dismissed 2 tip(s) |  |
| 18 | sleep | **PASS** | slept 1200ms |  |
| 19 | tap_text | **PASS** | tap 'أذكار الصباح' @ (795,489) |  |
| 20 | sleep | **PASS** | slept 3000ms |  |
| 21 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 22 | sleep | **PASS** | slept 1500ms |  |
| 23 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 01_star_empty.png |  |
| 24 | probe_clickables | **PASS** | 2 unlabeled clickables: #0 @(133,513) Button / #1 @(133,1721) Button |  |
| 25 | tap_unlabeled_clickable | **PASS** | tap 'unlabeled#0' @ (133,513) |  |
| 26 | sleep | **PASS** | slept 1500ms |  |
| 27 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 02_star_filled.png |  |
| 28 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 29 | logcat_mark | **PASS** | logcat/favorited.txt |  |
| 30 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 31 | sleep | **PASS** | slept 1500ms |  |
| 32 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 33 | sleep | **PASS** | slept 9000ms |  |
| 34 | assert_running | **PASS** | com.flc.azkari pid=5698 |  |
| 35 | dismiss_tips | **PASS** | no tips |  |
| 36 | sleep | **PASS** | slept 1200ms |  |
| 37 | tap_tab | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 38 | sleep | **PASS** | slept 2500ms |  |
| 39 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 40 | sleep | **PASS** | slept 1200ms |  |
| 41 | tap_text | **PASS** | tap 'أذكار الصباح' @ (795,489) |  |
| 42 | sleep | **PASS** | slept 3000ms |  |
| 43 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 44 | sleep | **PASS** | slept 1500ms |  |
| 45 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 03_after_restart_star.png |  |
| 46 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 47 | tap_unlabeled_clickable | **PASS** | tap 'unlabeled#0' @ (133,513) |  |
| 48 | sleep | **PASS** | slept 1500ms |  |
| 49 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 04_after_unstar.png |  |
| 50 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 51 | logcat_mark | **PASS** | logcat/unstarred.txt |  |
| 52 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 53 | sleep | **PASS** | slept 1500ms |  |
| 54 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 55 | sleep | **PASS** | slept 9000ms |  |
| 56 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 57 | sleep | **PASS** | slept 1200ms |  |
| 58 | tap_tab | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 59 | sleep | **PASS** | slept 2500ms |  |
| 60 | dismiss_tips | **PASS** | no tips |  |
| 61 | sleep | **PASS** | slept 1200ms |  |
| 62 | tap_text | **PASS** | tap 'أذكار الصباح' @ (795,489) |  |
| 63 | sleep | **PASS** | slept 3000ms |  |
| 64 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 65 | sleep | **PASS** | slept 1500ms |  |
| 66 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 05_after_restart_unstar.png |  |
| 67 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 68 | tap_tab | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 69 | sleep | **PASS** | slept 2500ms |  |
| 70 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 71 | sleep | **PASS** | slept 1000ms |  |
| 72 | tap_text | **PASS** | tap 'المفضلة' @ (540,1440) |  |
| 73 | sleep | **PASS** | slept 2500ms |  |
| 74 | snapshot | **PASS** | 454867513813d485 (17 nodes) -> 06_favorites_screen.png |  |
| 75 | assert_no_crash | **PASS** | no crash ✓ |  |
| 76 | logcat_mark | **PASS** | logcat/final.txt |  |
