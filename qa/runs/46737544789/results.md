# QA run

run_id: 46737544789
request: manual
scenario: r18q-habits-sleep
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 174 · pass 147 · fail 1 · blocked 26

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
| 33 | tap_xy | **PASS** | tap (360,648) |  |
| 34 | sleep | **PASS** | slept 120ms |  |
| 35 | tap_xy | **PASS** | tap (360,678) |  |
| 36 | sleep | **PASS** | slept 120ms |  |
| 37 | tap_xy | **PASS** | tap (360,708) |  |
| 38 | sleep | **PASS** | slept 120ms |  |
| 39 | tap_xy | **PASS** | tap (360,648) |  |
| 40 | sleep | **PASS** | slept 120ms |  |
| 41 | tap_xy | **PASS** | tap (360,678) |  |
| 42 | sleep | **PASS** | slept 120ms |  |
| 43 | tap_xy | **PASS** | tap (360,708) |  |
| 44 | sleep | **PASS** | slept 120ms |  |
| 45 | tap_xy | **PASS** | tap (360,648) |  |
| 46 | sleep | **PASS** | slept 120ms |  |
| 47 | tap_xy | **PASS** | tap (360,678) |  |
| 48 | sleep | **PASS** | slept 120ms |  |
| 49 | tap_xy | **PASS** | tap (360,708) |  |
| 50 | sleep | **PASS** | slept 120ms |  |
| 51 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_51_tap_text.txt, shots/51_tap_text_FAIL.png |
| 52 | sleep | **PASS** | slept 400ms |  |
| 53 | swipe | **PASS** | swipe |  |
| 54 | sleep | **PASS** | slept 1200ms |  |
| 55 | swipe | **PASS** | swipe |  |
| 56 | sleep | **PASS** | slept 1200ms |  |
| 57 | swipe | **PASS** | swipe |  |
| 58 | sleep | **PASS** | slept 1200ms |  |
| 59 | swipe | **PASS** | swipe |  |
| 60 | sleep | **PASS** | slept 1200ms |  |
| 61 | tap_xy | **PASS** | tap (360,434) |  |
| 62 | sleep | **PASS** | slept 120ms |  |
| 63 | tap_xy | **PASS** | tap (360,464) |  |
| 64 | sleep | **PASS** | slept 120ms |  |
| 65 | tap_xy | **PASS** | tap (360,494) |  |
| 66 | sleep | **PASS** | slept 120ms |  |
| 67 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_67_tap_text.txt, shots/67_tap_text_FAIL.png |
| 68 | sleep | **PASS** | slept 400ms |  |
| 69 | swipe | **PASS** | swipe |  |
| 70 | sleep | **PASS** | slept 1200ms |  |
| 71 | swipe | **PASS** | swipe |  |
| 72 | sleep | **PASS** | slept 1200ms |  |
| 73 | tap_xy | **PASS** | tap (360,480) |  |
| 74 | sleep | **PASS** | slept 120ms |  |
| 75 | tap_xy | **PASS** | tap (360,510) |  |
| 76 | sleep | **PASS** | slept 120ms |  |
| 77 | tap_xy | **PASS** | tap (360,540) |  |
| 78 | sleep | **PASS** | slept 120ms |  |
| 79 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_79_tap_text.txt, shots/79_tap_text_FAIL.png |
| 80 | sleep | **PASS** | slept 400ms |  |
| 81 | swipe | **PASS** | swipe |  |
| 82 | sleep | **PASS** | slept 1200ms |  |
| 83 | tap_xy | **PASS** | tap (360,627) |  |
| 84 | sleep | **PASS** | slept 120ms |  |
| 85 | tap_xy | **PASS** | tap (360,657) |  |
| 86 | sleep | **PASS** | slept 120ms |  |
| 87 | tap_xy | **PASS** | tap (360,687) |  |
| 88 | sleep | **PASS** | slept 120ms |  |
| 89 | tap_xy | **PASS** | tap (360,627) |  |
| 90 | sleep | **PASS** | slept 120ms |  |
| 91 | tap_xy | **PASS** | tap (360,657) |  |
| 92 | sleep | **PASS** | slept 120ms |  |
| 93 | tap_xy | **PASS** | tap (360,687) |  |
| 94 | sleep | **PASS** | slept 120ms |  |
| 95 | tap_xy | **PASS** | tap (360,627) |  |
| 96 | sleep | **PASS** | slept 120ms |  |
| 97 | tap_xy | **PASS** | tap (360,657) |  |
| 98 | sleep | **PASS** | slept 120ms |  |
| 99 | tap_xy | **PASS** | tap (360,687) |  |
| 100 | sleep | **PASS** | slept 120ms |  |
| 101 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_101_tap_text.txt, shots/101_tap_text_FAIL.png |
| 102 | sleep | **PASS** | slept 400ms |  |
| 103 | swipe | **PASS** | swipe |  |
| 104 | sleep | **PASS** | slept 1200ms |  |
| 105 | swipe | **PASS** | swipe |  |
| 106 | sleep | **PASS** | slept 1200ms |  |
| 107 | tap_xy | **PASS** | tap (360,473) |  |
| 108 | sleep | **PASS** | slept 120ms |  |
| 109 | tap_xy | **PASS** | tap (360,503) |  |
| 110 | sleep | **PASS** | slept 120ms |  |
| 111 | tap_xy | **PASS** | tap (360,533) |  |
| 112 | sleep | **PASS** | slept 120ms |  |
| 113 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_113_tap_text.txt, shots/113_tap_text_FAIL.png |
| 114 | sleep | **PASS** | slept 400ms |  |
| 115 | swipe | **PASS** | swipe |  |
| 116 | sleep | **PASS** | slept 1200ms |  |
| 117 | tap_xy | **PASS** | tap (360,675) |  |
| 118 | sleep | **PASS** | slept 120ms |  |
| 119 | tap_xy | **PASS** | tap (360,705) |  |
| 120 | sleep | **PASS** | slept 120ms |  |
| 121 | tap_xy | **PASS** | tap (360,735) |  |
| 122 | sleep | **PASS** | slept 120ms |  |
| 123 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_123_tap_text.txt, shots/123_tap_text_FAIL.png |
| 124 | sleep | **PASS** | slept 400ms |  |
| 125 | swipe | **PASS** | swipe |  |
| 126 | sleep | **PASS** | slept 1200ms |  |
| 127 | swipe | **PASS** | swipe |  |
| 128 | sleep | **PASS** | slept 1200ms |  |
| 129 | tap_xy | **PASS** | tap (360,1118) |  |
| 130 | sleep | **PASS** | slept 120ms |  |
| 131 | tap_xy | **PASS** | tap (360,1148) |  |
| 132 | sleep | **PASS** | slept 120ms |  |
| 133 | tap_xy | **PASS** | tap (360,1178) |  |
| 134 | sleep | **PASS** | slept 120ms |  |
| 135 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إلغاء' (text/desc) | logcat/fail_135_tap_text.txt, shots/135_tap_text_FAIL.png |
| 136 | sleep | **PASS** | slept 400ms |  |
| 137 | sleep | **PASS** | slept 1500ms |  |
| 138 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 139 | logcat_mark | **PASS** | logcat/after_complete.txt |  |
| 140 | dump | **PASS** | ui/zz_reader_done.xml (28 nodes) |  |
| 141 | shot | **PASS** | shots/zz_reader_done.png |  |
| 142 | tap_xy | **PASS** | tap (360,120) |  |
| 143 | sleep | **PASS** | slept 600ms |  |
| 144 | tap_xy | **PASS** | tap (360,120) |  |
| 145 | sleep | **PASS** | slept 800ms |  |
| 146 | back | **PASS** | back |  |
| 147 | sleep | **PASS** | slept 1800ms |  |
| 148 | tap_tab | **FAIL** | LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات | logcat/fail_148_tap_tab.txt, shots/148_tap_tab_FAIL.png |
| 149 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 150 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 151 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 152 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 153 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 154 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 155 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 156 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 157 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 158 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 159 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 160 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 161 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 162 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 163 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 164 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 165 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 166 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 167 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 168 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 169 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 170 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 171 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 172 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 173 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |
| 174 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab) |  |

## FAIL
- **148 tap_tab**: LookupError: لم أصل إلى تبويب 'المهام اليومية' بعد 4 محاولات

## BLOCKED
- **149 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **150 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **151 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **152 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **153 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **154 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **155 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **156 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **157 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **158 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **159 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **160 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **161 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **162 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **163 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **164 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **165 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **166 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **167 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **168 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **169 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **170 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **171 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **172 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **173 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
- **174 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 148 (tap_tab)
