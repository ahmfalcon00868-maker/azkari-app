# QA run

run_id: 46733099717
request: manual
scenario: r18s-habits-sleep
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 163 · pass 101 · fail 1 · blocked 61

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
| 57 | tap_xy | **PASS** | tap (360,924) |  |
| 58 | sleep | **PASS** | slept 200ms |  |
| 59 | tap_xy | **PASS** | tap (360,924) |  |
| 60 | sleep | **PASS** | slept 200ms |  |
| 61 | tap_xy | **PASS** | tap (360,924) |  |
| 62 | sleep | **PASS** | slept 200ms |  |
| 63 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_63_tap_text.txt, shots/63_tap_text_FAIL.png |
| 64 | sleep | **PASS** | slept 400ms |  |
| 65 | swipe | **PASS** | swipe |  |
| 66 | sleep | **PASS** | slept 1200ms |  |
| 67 | swipe | **PASS** | swipe |  |
| 68 | sleep | **PASS** | slept 1200ms |  |
| 69 | tap_xy | **PASS** | tap (360,478) |  |
| 70 | sleep | **PASS** | slept 200ms |  |
| 71 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_71_tap_text.txt, shots/71_tap_text_FAIL.png |
| 72 | sleep | **PASS** | slept 400ms |  |
| 73 | swipe | **PASS** | swipe |  |
| 74 | sleep | **PASS** | slept 1200ms |  |
| 75 | tap_xy | **PASS** | tap (360,630) |  |
| 76 | sleep | **PASS** | slept 200ms |  |
| 77 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_77_tap_text.txt, shots/77_tap_text_FAIL.png |
| 78 | sleep | **PASS** | slept 400ms |  |
| 79 | swipe | **PASS** | swipe |  |
| 80 | sleep | **PASS** | slept 1200ms |  |
| 81 | swipe | **PASS** | swipe |  |
| 82 | sleep | **PASS** | slept 1200ms |  |
| 83 | swipe | **PASS** | swipe |  |
| 84 | sleep | **PASS** | slept 1200ms |  |
| 85 | swipe | **PASS** | swipe |  |
| 86 | sleep | **PASS** | slept 1200ms |  |
| 87 | tap_xy | **PASS** | tap (360,1148) |  |
| 88 | sleep | **PASS** | slept 200ms |  |
| 89 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_89_tap_text.txt, shots/89_tap_text_FAIL.png |
| 90 | sleep | **PASS** | slept 400ms |  |
| 91 | sleep | **PASS** | slept 1500ms |  |
| 92 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 93 | logcat_mark | **PASS** | logcat/after_complete.txt |  |
| 94 | dump | **PASS** | ui/zz_reader_done.xml (28 nodes) |  |
| 95 | shot | **PASS** | shots/zz_reader_done.png |  |
| 96 | tap_xy | **PASS** | tap (360,120) |  |
| 97 | sleep | **PASS** | slept 600ms |  |
| 98 | tap_xy | **PASS** | tap (360,120) |  |
| 99 | sleep | **PASS** | slept 800ms |  |
| 100 | back | **PASS** | back |  |
| 101 | sleep | **PASS** | slept 1800ms |  |
| 102 | tap_tab | **FAIL** | LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات | logcat/fail_102_tap_tab.txt, shots/102_tap_tab_FAIL.png |
| 103 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 104 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 105 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 106 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 107 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 108 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 109 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 110 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 111 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 112 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 113 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 114 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 115 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 116 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 117 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 118 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 119 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 120 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 121 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 122 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 123 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 124 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 125 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 126 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 127 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 128 | back | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 129 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 130 | scroll_up | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 131 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 132 | scroll_up | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 133 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 134 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 135 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 136 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 137 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 138 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 139 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 140 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 141 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 142 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 143 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 144 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 145 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 146 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 147 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 148 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 149 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 150 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 151 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 152 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 153 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 154 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 155 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 156 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 157 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 158 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 159 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 160 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 161 | swipe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 162 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |
| 163 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab) |  |

## FAIL
- **102 tap_tab**: LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات

## BLOCKED
- **103 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **104 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **105 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **106 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **107 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **108 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **109 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **110 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **111 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **112 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **113 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **114 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **115 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **116 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **117 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **118 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **119 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **120 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **121 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **122 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **123 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **124 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **125 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **126 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **127 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **128 back**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **129 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **130 scroll_up**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **131 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **132 scroll_up**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **133 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **134 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **135 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **136 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **137 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **138 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **139 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **140 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **141 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **142 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **143 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **144 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **145 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **146 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **147 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **148 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **149 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **150 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **151 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **152 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **153 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **154 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **155 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **156 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **157 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **158 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **159 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **160 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **161 swipe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **162 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
- **163 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 102 (tap_tab)
