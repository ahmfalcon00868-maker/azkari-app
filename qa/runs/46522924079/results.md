# QA run

run_id: 46522924079
request: r12c-favorites-persistence
scenario: r12c-favorites-persistence
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: FAIL** — steps 86 · pass 46 · fail 1 · blocked 39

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
| 10 | tap_text | **PASS** | tap 'تم' @ (262,1503) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1200ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 15 | tap_text | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 16 | sleep | **PASS** | slept 2500ms |  |
| 17 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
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
| 28 | logcat_mark | **PASS** | logcat/favorited.txt |  |
| 29 | back | **PASS** | back |  |
| 30 | sleep | **PASS** | slept 2000ms |  |
| 31 | tap_text | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 32 | sleep | **PASS** | slept 2500ms |  |
| 33 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 34 | sleep | **PASS** | slept 1000ms |  |
| 35 | tap_text | **PASS** | tap 'المفضلة' @ (540,1440) |  |
| 36 | sleep | **PASS** | slept 2500ms |  |
| 37 | snapshot | **PASS** | 454867513813d485 (17 nodes) -> 03_favorites_screen.png |  |
| 38 | probe | **PASS** | probe found: اضغط القلب |  |
| 39 | logcat_mark | **PASS** | logcat/favorites_after_favorite.txt |  |
| 40 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 41 | sleep | **PASS** | slept 1500ms |  |
| 42 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 43 | sleep | **PASS** | slept 9000ms |  |
| 44 | assert_running | **PASS** | com.flc.azkari pid=5775 |  |
| 45 | dismiss_tips | **PASS** | no tips |  |
| 46 | sleep | **PASS** | slept 1000ms |  |
| 47 | tap_text | **FAIL** | LookupError: لا عنصر يحتوي 'الأذكار' (text/desc) | logcat/fail_47_tap_text.txt, shots/47_tap_text_FAIL.png |
| 48 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 49 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 50 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 51 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 52 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 53 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 54 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 55 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 56 | tap_unlabeled_clickable | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 57 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 58 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 59 | back | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 60 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 61 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 62 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 63 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 64 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 65 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 66 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 67 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 68 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 69 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 70 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 71 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 72 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 73 | assert_running | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 74 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 75 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 76 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 77 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 78 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 79 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 80 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 81 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 82 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 83 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 84 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 85 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |
| 86 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text) |  |

## FAIL
- **47 tap_text**: LookupError: لا عنصر يحتوي 'الأذكار' (text/desc)

## BLOCKED
- **48 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **49 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **50 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **51 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **52 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **53 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **54 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **55 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **56 tap_unlabeled_clickable**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **57 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **58 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **59 back**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **60 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **61 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **62 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **63 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **64 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **65 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **66 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **67 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **68 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **69 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **70 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **71 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **72 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **73 assert_running**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **74 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **75 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **76 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **77 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **78 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **79 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **80 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **81 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **82 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **83 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **84 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **85 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
- **86 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 47 (tap_text)
