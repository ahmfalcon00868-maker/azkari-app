# QA run

run_id: 46719275985
request: manual
scenario: r18b-habits-sleep-nohabit-restart
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 159 · pass 92 · fail 1 · blocked 66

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
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1138) |  |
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
| 21 | tap_text | **PASS** | tap 'أذكار النوم' @ (529,770) |  |
| 22 | sleep | **PASS** | slept 3000ms |  |
| 23 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 24 | sleep | **PASS** | slept 1000ms |  |
| 25 | dump | **PASS** | ui/01_sleep_reader.xml (28 nodes) |  |
| 26 | shot | **PASS** | shots/01_sleep_reader.png |  |
| 27 | logcat_mark | **PASS** | logcat/sleep_reader_open.txt |  |
| 28 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 29 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 30 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 31 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 32 | swipe | **PASS** | swipe |  |
| 33 | sleep | **PASS** | slept 250ms |  |
| 34 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 35 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 36 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 37 | swipe | **PASS** | swipe |  |
| 38 | sleep | **PASS** | slept 250ms |  |
| 39 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 40 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 41 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 42 | swipe | **PASS** | swipe |  |
| 43 | sleep | **PASS** | slept 250ms |  |
| 44 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 45 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 46 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 47 | swipe | **PASS** | swipe |  |
| 48 | sleep | **PASS** | slept 250ms |  |
| 49 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 50 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 51 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 52 | swipe | **PASS** | swipe |  |
| 53 | sleep | **PASS** | slept 250ms |  |
| 54 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 55 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 56 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 57 | swipe | **PASS** | swipe |  |
| 58 | sleep | **PASS** | slept 250ms |  |
| 59 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 60 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 61 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 62 | swipe | **PASS** | swipe |  |
| 63 | sleep | **PASS** | slept 250ms |  |
| 64 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 65 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 66 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 67 | swipe | **PASS** | swipe |  |
| 68 | sleep | **PASS** | slept 250ms |  |
| 69 | tap_xy | **PASS** | tap (360,120) |  |
| 70 | sleep | **PASS** | slept 1000ms |  |
| 71 | tap_xy | **PASS** | tap (360,120) |  |
| 72 | sleep | **PASS** | slept 800ms |  |
| 73 | dump | **PASS** | ui/02_sleep_after_completion.xml (28 nodes) |  |
| 74 | shot | **PASS** | shots/02_sleep_after_completion.png |  |
| 75 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 76 | logcat_mark | **PASS** | logcat/sleep_complete.txt |  |
| 77 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 78 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 79 | sleep | **PASS** | slept 250ms |  |
| 80 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 81 | tap_regex | **PASS** | tap '0' @ (360,231) |  |
| 82 | sleep | **PASS** | slept 250ms |  |
| 83 | tap_xy | **PASS** | tap (360,120) |  |
| 84 | sleep | **PASS** | slept 1000ms |  |
| 85 | tap_xy | **PASS** | tap (360,120) |  |
| 86 | sleep | **PASS** | slept 800ms |  |
| 87 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 88 | logcat_mark | **PASS** | logcat/sleep_repeat.txt |  |
| 89 | tap_tab | **PASS** | tap 'الأذكار' @ (336,104) |  |
| 90 | sleep | **PASS** | slept 2500ms |  |
| 91 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 92 | sleep | **PASS** | slept 1000ms |  |
| 93 | tap_text | **FAIL** | LookupError: لا عنصر يحتوي 'أذكار الاستيقاظ' (text/desc) | logcat/fail_93_tap_text.txt, shots/93_tap_text_FAIL.png |
| 94 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 95 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 96 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 97 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 98 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 99 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 100 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 101 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 102 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 103 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 104 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 105 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 106 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 107 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 108 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 109 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 110 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 111 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 112 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 113 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 114 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 115 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 116 | tap_regex | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 117 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 118 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 119 | tap_xy | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 120 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 121 | tap_xy | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 122 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 123 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 124 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 125 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 126 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 127 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 128 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 129 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 130 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 131 | probe_clickables | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 132 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 133 | tap_xy | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 134 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 135 | tap_xy | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 136 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 137 | tap_xy | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 138 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 139 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 140 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 141 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 142 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 143 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 144 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 145 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 146 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 147 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 148 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 149 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 150 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 151 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 152 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 153 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 154 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 155 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 156 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 157 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 158 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |
| 159 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text) |  |

## FAIL
- **93 tap_text**: LookupError: لا عنصر يحتوي 'أذكار الاستيقاظ' (text/desc)

## BLOCKED
- **94 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **95 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **96 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **97 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **98 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **99 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **100 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **101 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **102 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **103 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **104 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **105 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **106 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **107 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **108 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **109 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **110 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **111 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **112 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **113 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **114 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **115 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **116 tap_regex**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **117 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **118 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **119 tap_xy**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **120 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **121 tap_xy**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **122 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **123 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **124 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **125 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **126 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **127 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **128 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **129 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **130 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **131 probe_clickables**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **132 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **133 tap_xy**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **134 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **135 tap_xy**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **136 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **137 tap_xy**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **138 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **139 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **140 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **141 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **142 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **143 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **144 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **145 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **146 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **147 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **148 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **149 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **150 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **151 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **152 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **153 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **154 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **155 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **156 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **157 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **158 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
- **159 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 93 (tap_text)
