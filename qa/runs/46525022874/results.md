# QA run

run_id: 46525022874
request: r13a-habits-discover
scenario: r13a-habits-discover
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 39 · pass 39 · fail 0 · blocked 0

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
| 10 | tap_text | **PASS** | tap 'تم' @ (262,1448) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 01_home_tiles.png |  |
| 15 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 16 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 17 | logcat_mark | **PASS** | logcat/baseline.txt |  |
| 18 | tap_text | **PASS** | tap 'أذكار الصباح' @ (540,1433) |  |
| 19 | sleep | **PASS** | slept 3000ms |  |
| 20 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 21 | sleep | **PASS** | slept 1200ms |  |
| 22 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 02_morning_reader.png |  |
| 23 | probe | **PASS** | probe found: تم |  |
| 24 | tap_unlabeled_clickable | **PASS** | tap 'unlabeled#0' @ (133,513) |  |
| 25 | sleep | **PASS** | slept 1200ms |  |
| 26 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 03_after_one_tap.png |  |
| 27 | back | **PASS** | back |  |
| 28 | sleep | **PASS** | slept 2500ms |  |
| 29 | snapshot | **PASS** | f7813aa55faf4da4 (37 nodes) -> 04_home_after_visit.png |  |
| 30 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 31 | logcat_mark | **PASS** | logcat/after_visit.txt |  |
| 32 | tap_text | **PASS** | tap 'الإنجازات' @ (178,1307) |  |
| 33 | sleep | **PASS** | slept 2500ms |  |
| 34 | snapshot | **PASS** | 726731fda0f5dd0d (58 nodes) -> 05_achievements.png |  |
| 35 | probe | **PASS** | probe found: المواظبة, إنجاز |  |
| 36 | back | **PASS** | back |  |
| 37 | sleep | **PASS** | slept 1500ms |  |
| 38 | assert_no_crash | **PASS** | no crash ✓ |  |
| 39 | logcat_mark | **PASS** | logcat/final.txt |  |
