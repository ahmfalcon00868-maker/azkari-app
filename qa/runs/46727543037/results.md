# QA run

run_id: 46727543037
request: manual
scenario: r18u-habits-sleep
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 122 · pass 96 · fail 1 · blocked 25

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
| 30 | sleep | **PASS** | slept 1200ms |  |
| 31 | tap_xy | **PASS** | tap (360,978) |  |
| 32 | sleep | **PASS** | slept 150ms |  |
| 33 | tap_xy | **PASS** | tap (360,978) |  |
| 34 | sleep | **PASS** | slept 150ms |  |
| 35 | tap_xy | **PASS** | tap (360,978) |  |
| 36 | sleep | **PASS** | slept 150ms |  |
| 37 | swipe | **PASS** | swipe |  |
| 38 | sleep | **PASS** | slept 1200ms |  |
| 39 | swipe | **PASS** | swipe |  |
| 40 | sleep | **PASS** | slept 1200ms |  |
| 41 | tap_xy | **PASS** | tap (360,1248) |  |
| 42 | sleep | **PASS** | slept 150ms |  |
| 43 | swipe | **PASS** | swipe |  |
| 44 | sleep | **PASS** | slept 1200ms |  |
| 45 | swipe | **PASS** | swipe |  |
| 46 | sleep | **PASS** | slept 1200ms |  |
| 47 | tap_xy | **PASS** | tap (360,1194) |  |
| 48 | sleep | **PASS** | slept 150ms |  |
| 49 | swipe | **PASS** | swipe |  |
| 50 | sleep | **PASS** | slept 1200ms |  |
| 51 | tap_xy | **PASS** | tap (360,1274) |  |
| 52 | sleep | **PASS** | slept 150ms |  |
| 53 | tap_xy | **PASS** | tap (360,1274) |  |
| 54 | sleep | **PASS** | slept 150ms |  |
| 55 | tap_xy | **PASS** | tap (360,1274) |  |
| 56 | sleep | **PASS** | slept 150ms |  |
| 57 | swipe | **PASS** | swipe |  |
| 58 | sleep | **PASS** | slept 1200ms |  |
| 59 | tap_xy | **PASS** | tap (360,1354) |  |
| 60 | sleep | **PASS** | slept 150ms |  |
| 61 | swipe | **PASS** | swipe |  |
| 62 | sleep | **PASS** | slept 1200ms |  |
| 63 | swipe | **PASS** | swipe |  |
| 64 | sleep | **PASS** | slept 1200ms |  |
| 65 | tap_xy | **PASS** | tap (360,1173) |  |
| 66 | sleep | **PASS** | slept 150ms |  |
| 67 | swipe | **PASS** | swipe |  |
| 68 | sleep | **PASS** | slept 1200ms |  |
| 69 | swipe | **PASS** | swipe |  |
| 70 | sleep | **PASS** | slept 1200ms |  |
| 71 | tap_xy | **PASS** | tap (360,1263) |  |
| 72 | sleep | **PASS** | slept 150ms |  |
| 73 | swipe | **PASS** | swipe |  |
| 74 | sleep | **PASS** | slept 1200ms |  |
| 75 | swipe | **PASS** | swipe |  |
| 76 | sleep | **PASS** | slept 1200ms |  |
| 77 | swipe | **PASS** | swipe |  |
| 78 | sleep | **PASS** | slept 1200ms |  |
| 79 | sleep | **PASS** | slept 1500ms |  |
| 80 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 81 | logcat_mark | **PASS** | logcat/after_complete.txt |  |
| 82 | dump | **PASS** | ui/zz_reader_done.xml (22 nodes) |  |
| 83 | shot | **PASS** | shots/zz_reader_done.png |  |
| 84 | tap_xy | **PASS** | tap (360,1263) |  |
| 85 | sleep | **PASS** | slept 250ms |  |
| 86 | tap_xy | **PASS** | tap (360,1263) |  |
| 87 | sleep | **PASS** | slept 250ms |  |
| 88 | tap_xy | **PASS** | tap (360,1263) |  |
| 89 | sleep | **PASS** | slept 250ms |  |
| 90 | tap_xy | **PASS** | tap (360,1263) |  |
| 91 | sleep | **PASS** | slept 250ms |  |
| 92 | tap_xy | **PASS** | tap (360,1263) |  |
| 93 | sleep | **PASS** | slept 250ms |  |
| 94 | sleep | **PASS** | slept 1500ms |  |
| 95 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 96 | logcat_mark | **PASS** | logcat/after_extra_taps.txt |  |
| 97 | tap_tab | **FAIL** | LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات | logcat/fail_97_tap_tab.txt, shots/97_tap_tab_FAIL.png |
| 98 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 99 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 100 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 101 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 102 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 103 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 104 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 105 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 106 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 107 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 108 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 109 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 110 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 111 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 112 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 113 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 114 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 115 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 116 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 117 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 118 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 119 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 120 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 121 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |
| 122 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab) |  |

## FAIL
- **97 tap_tab**: LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات

## BLOCKED
- **98 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **99 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **100 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **101 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **102 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **103 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **104 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **105 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **106 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **107 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **108 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **109 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **110 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **111 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **112 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **113 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **114 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **115 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **116 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **117 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **118 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **119 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **120 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **121 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
- **122 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 97 (tap_tab)
