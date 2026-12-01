# QA run

run_id: 46729355928
request: manual
scenario: r18s-habits-sleep
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 124 · pass 97 · fail 1 · blocked 26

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
| 27 | sleep | **PASS** | slept 1200ms |  |
| 28 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 29 | logcat_mark | **PASS** | logcat/reader_open.txt |  |
| 30 | sleep | **PASS** | slept 1200ms |  |
| 31 | swipe | **PASS** | swipe |  |
| 32 | sleep | **PASS** | slept 1200ms |  |
| 33 | tap_xy | **PASS** | tap (360,628) |  |
| 34 | sleep | **PASS** | slept 200ms |  |
| 35 | tap_xy | **PASS** | tap (360,628) |  |
| 36 | sleep | **PASS** | slept 200ms |  |
| 37 | tap_xy | **PASS** | tap (360,628) |  |
| 38 | sleep | **PASS** | slept 200ms |  |
| 39 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_39_tap_text.txt, shots/39_tap_text_FAIL.png |
| 40 | sleep | **PASS** | slept 400ms |  |
| 41 | swipe | **PASS** | swipe |  |
| 42 | sleep | **PASS** | slept 1200ms |  |
| 43 | swipe | **PASS** | swipe |  |
| 44 | sleep | **PASS** | slept 1200ms |  |
| 45 | swipe | **PASS** | swipe |  |
| 46 | sleep | **PASS** | slept 1200ms |  |
| 47 | tap_xy | **PASS** | tap (360,548) |  |
| 48 | sleep | **PASS** | slept 200ms |  |
| 49 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_49_tap_text.txt, shots/49_tap_text_FAIL.png |
| 50 | sleep | **PASS** | slept 400ms |  |
| 51 | swipe | **PASS** | swipe |  |
| 52 | sleep | **PASS** | slept 1200ms |  |
| 53 | swipe | **PASS** | swipe |  |
| 54 | sleep | **PASS** | slept 1200ms |  |
| 55 | tap_xy | **PASS** | tap (360,494) |  |
| 56 | sleep | **PASS** | slept 200ms |  |
| 57 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_57_tap_text.txt, shots/57_tap_text_FAIL.png |
| 58 | sleep | **PASS** | slept 400ms |  |
| 59 | swipe | **PASS** | swipe |  |
| 60 | sleep | **PASS** | slept 1200ms |  |
| 61 | tap_xy | **PASS** | tap (360,591) |  |
| 62 | sleep | **PASS** | slept 200ms |  |
| 63 | tap_xy | **PASS** | tap (360,591) |  |
| 64 | sleep | **PASS** | slept 200ms |  |
| 65 | tap_xy | **PASS** | tap (360,591) |  |
| 66 | sleep | **PASS** | slept 200ms |  |
| 67 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_67_tap_text.txt, shots/67_tap_text_FAIL.png |
| 68 | sleep | **PASS** | slept 400ms |  |
| 69 | swipe | **PASS** | swipe |  |
| 70 | sleep | **PASS** | slept 1200ms |  |
| 71 | tap_xy | **PASS** | tap (360,671) |  |
| 72 | sleep | **PASS** | slept 200ms |  |
| 73 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_73_tap_text.txt, shots/73_tap_text_FAIL.png |
| 74 | sleep | **PASS** | slept 400ms |  |
| 75 | swipe | **PASS** | swipe |  |
| 76 | sleep | **PASS** | slept 1200ms |  |
| 77 | swipe | **PASS** | swipe |  |
| 78 | sleep | **PASS** | slept 1200ms |  |
| 79 | tap_xy | **PASS** | tap (360,473) |  |
| 80 | sleep | **PASS** | slept 200ms |  |
| 81 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_81_tap_text.txt, shots/81_tap_text_FAIL.png |
| 82 | sleep | **PASS** | slept 400ms |  |
| 83 | swipe | **PASS** | swipe |  |
| 84 | sleep | **PASS** | slept 1200ms |  |
| 85 | swipe | **PASS** | swipe |  |
| 86 | sleep | **PASS** | slept 1200ms |  |
| 87 | swipe | **PASS** | swipe |  |
| 88 | sleep | **PASS** | slept 1200ms |  |
| 89 | tap_xy | **PASS** | tap (360,1148) |  |
| 90 | sleep | **PASS** | slept 200ms |  |
| 91 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_91_tap_text.txt, shots/91_tap_text_FAIL.png |
| 92 | sleep | **PASS** | slept 400ms |  |
| 93 | sleep | **PASS** | slept 1500ms |  |
| 94 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 95 | logcat_mark | **PASS** | logcat/after_complete.txt |  |
| 96 | dump | **PASS** | ui/zz_reader_done.xml (15 nodes) |  |
| 97 | shot | **PASS** | shots/zz_reader_done.png |  |
| 98 | tap_tab | **FAIL** | LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات | logcat/fail_98_tap_tab.txt, shots/98_tap_tab_FAIL.png |
| 99 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 100 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 101 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 102 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 103 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 104 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 105 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 106 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 107 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 108 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 109 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 110 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 111 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 112 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 113 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 114 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 115 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 116 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 117 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 118 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 119 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 120 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 121 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 122 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 123 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |
| 124 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab) |  |

## FAIL
- **98 tap_tab**: LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات

## BLOCKED
- **99 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **100 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **101 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **102 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **103 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **104 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **105 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **106 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **107 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **108 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **109 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **110 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **111 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **112 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **113 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **114 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **115 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **116 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **117 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **118 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **119 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **120 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **121 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **122 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **123 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
- **124 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 98 (tap_tab)
