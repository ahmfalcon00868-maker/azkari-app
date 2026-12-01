# QA run

run_id: 46716742617
request: manual
scenario: r18a-favorites-add-remove-f12
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 97 · pass 74 · fail 1 · blocked 22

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
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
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
| 34 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 35 | logcat_mark | **PASS** | logcat/after_add.txt |  |
| 36 | tap_xy | **PASS** | tap (360,120) |  |
| 37 | sleep | **PASS** | slept 1000ms |  |
| 38 | tap_xy | **PASS** | tap (360,120) |  |
| 39 | sleep | **PASS** | slept 800ms |  |
| 40 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 41 | sleep | **PASS** | slept 1500ms |  |
| 42 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 43 | sleep | **PASS** | slept 9000ms |  |
| 44 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 45 | sleep | **PASS** | slept 1200ms |  |
| 46 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 47 | sleep | **PASS** | slept 2500ms |  |
| 48 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 49 | sleep | **PASS** | slept 1000ms |  |
| 50 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 51 | sleep | **PASS** | slept 3000ms |  |
| 52 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 53 | sleep | **PASS** | slept 1000ms |  |
| 54 | dump | **PASS** | ui/03_after_restart_reader.xml (28 nodes) |  |
| 55 | shot | **PASS** | shots/03_after_restart_reader.png |  |
| 56 | assert_text | **PASS** | assert_text 'إزالة من المفضلة' ✓ |  |
| 57 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 58 | tap_tab | **PASS** | tap 'المزيد' @ (105,1460) |  |
| 59 | sleep | **PASS** | slept 2500ms |  |
| 60 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 61 | sleep | **PASS** | slept 1000ms |  |
| 62 | tap_text | **PASS** | tap 'المفضلة' @ (360,1052) |  |
| 63 | sleep | **PASS** | slept 2500ms |  |
| 64 | dismiss_tips | **PASS** | no tips |  |
| 65 | sleep | **PASS** | slept 800ms |  |
| 66 | dump | **PASS** | ui/04_favorites_list.xml (20 nodes) |  |
| 67 | shot | **PASS** | shots/04_favorites_list.png |  |
| 68 | assert_text | **PASS** | assert_text 'إزالة من المفضلة' ✓ |  |
| 69 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 70 | logcat_mark | **PASS** | logcat/favorites_list.txt |  |
| 71 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (106,258) |  |
| 72 | sleep | **PASS** | slept 2000ms |  |
| 73 | dump | **PASS** | ui/05_after_remove.xml (22 nodes) |  |
| 74 | shot | **PASS** | shots/05_after_remove.png |  |
| 75 | assert_text | **FAIL** | AssertionError: 'لا توجد أذكار مفضلة بعد' غير موجود على الشاشة | logcat/fail_75_assert_text.txt, shots/75_assert_text_FAIL.png |
| 76 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 77 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 78 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 79 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 80 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 81 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 82 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 83 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 84 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 85 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 86 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 87 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 88 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 89 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 90 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 91 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 92 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 93 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 94 | assert_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 95 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 96 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |
| 97 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text) |  |

## FAIL
- **75 assert_text**: AssertionError: 'لا توجد أذكار مفضلة بعد' غير موجود على الشاشة

## BLOCKED
- **76 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **77 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **78 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **79 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **80 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **81 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **82 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **83 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **84 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **85 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **86 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **87 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **88 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **89 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **90 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **91 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **92 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **93 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **94 assert_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **95 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **96 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
- **97 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 75 (assert_text)
