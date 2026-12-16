# QA run

run_id: 46717935961
request: manual
scenario: r18a2-favorites-add-remove-f12
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 92 · pass 92 · fail 0 · blocked 0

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
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1180) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=ba7db27f33406220) |  |
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | logcat_mark | **PASS** | logcat/baseline.txt |  |
| 17 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 18 | sleep | **PASS** | slept 2500ms |  |
| 19 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 20 | sleep | **PASS** | slept 1000ms |  |
| 21 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 22 | sleep | **PASS** | slept 3000ms |  |
| 23 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 24 | sleep | **PASS** | slept 1000ms |  |
| 25 | dump | **PASS** | ui/01_reader_before_star.xml (28 nodes) |  |
| 26 | shot | **PASS** | shots/01_reader_before_star.png |  |
| 27 | assert_text | **PASS** | assert_text 'إضافة إلى المفضلة' ✓ |  |
| 28 | logcat_mark | **PASS** | logcat/before_star.txt |  |
| 29 | tap_desc | **PASS** | tap 'إضافة إلى المفضلة' @ (102,1370) |  |
| 30 | sleep | **PASS** | slept 1500ms |  |
| 31 | dump | **PASS** | ui/02_reader_after_star.xml (28 nodes) |  |
| 32 | shot | **PASS** | shots/02_reader_after_star.png |  |
| 33 | assert_text | **PASS** | assert_text 'إزالة من المفضلة' ✓ |  |
| 34 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 35 | logcat_mark | **PASS** | logcat/after_add.txt |  |
| 36 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 37 | sleep | **PASS** | slept 1500ms |  |
| 38 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 39 | sleep | **PASS** | slept 9000ms |  |
| 40 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 41 | sleep | **PASS** | slept 1200ms |  |
| 42 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 43 | sleep | **PASS** | slept 2500ms |  |
| 44 | dismiss_tips | **PASS** | no tips |  |
| 45 | sleep | **PASS** | slept 1000ms |  |
| 46 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 47 | sleep | **PASS** | slept 3000ms |  |
| 48 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 49 | sleep | **PASS** | slept 1000ms |  |
| 50 | dump | **PASS** | ui/03_after_restart_reader.xml (28 nodes) |  |
| 51 | shot | **PASS** | shots/03_after_restart_reader.png |  |
| 52 | assert_text | **PASS** | assert_text 'إزالة من المفضلة' ✓ |  |
| 53 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 54 | tap_tab | **PASS** | tap 'المزيد' @ (105,1460) |  |
| 55 | sleep | **PASS** | slept 2500ms |  |
| 56 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 57 | sleep | **PASS** | slept 1000ms |  |
| 58 | tap_text | **PASS** | tap 'المفضلة' @ (360,1052) |  |
| 59 | sleep | **PASS** | slept 2500ms |  |
| 60 | dismiss_tips | **PASS** | no tips |  |
| 61 | sleep | **PASS** | slept 800ms |  |
| 62 | dump | **PASS** | ui/04_favorites_list.xml (20 nodes) |  |
| 63 | shot | **PASS** | shots/04_favorites_list.png |  |
| 64 | assert_text | **PASS** | assert_text 'أذكار الصباح' ✓ |  |
| 65 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 66 | logcat_mark | **PASS** | logcat/before_remove.txt |  |
| 67 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (106,258) |  |
| 68 | sleep | **PASS** | slept 2500ms |  |
| 69 | dump | **PASS** | ui/05_after_remove.xml (22 nodes) |  |
| 70 | shot | **PASS** | shots/05_after_remove.png |  |
| 71 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 72 | logcat_mark | **PASS** | logcat/after_remove.txt |  |
| 73 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 74 | sleep | **PASS** | slept 1500ms |  |
| 75 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 76 | sleep | **PASS** | slept 9000ms |  |
| 77 | dismiss_tips | **PASS** | no tips |  |
| 78 | sleep | **PASS** | slept 1200ms |  |
| 79 | tap_tab | **PASS** | tap 'المزيد' @ (105,1460) |  |
| 80 | sleep | **PASS** | slept 2500ms |  |
| 81 | dismiss_tips | **PASS** | no tips |  |
| 82 | sleep | **PASS** | slept 1000ms |  |
| 83 | tap_text | **PASS** | tap 'المفضلة' @ (360,1052) |  |
| 84 | sleep | **PASS** | slept 2500ms |  |
| 85 | dismiss_tips | **PASS** | no tips |  |
| 86 | sleep | **PASS** | slept 800ms |  |
| 87 | dump | **PASS** | ui/06_after_restart_removed.xml (22 nodes) |  |
| 88 | shot | **PASS** | shots/06_after_restart_removed.png |  |
| 89 | assert_text | **PASS** | assert_text 'أذكار الصباح' ✓ |  |
| 90 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 91 | assert_no_crash | **PASS** | no crash ✓ |  |
| 92 | logcat_mark | **PASS** | logcat/final.txt |  |
