# QA run

run_id: 46521317846
request: r12a-favorites-discover
scenario: r12a-favorites-discover
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: FAIL** — steps 48 · pass 36 · fail 2 · blocked 10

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
| 15 | logcat_mark | **PASS** | logcat/home.txt |  |
| 16 | tap_text | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 17 | sleep | **PASS** | slept 2500ms |  |
| 18 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 19 | sleep | **PASS** | slept 1200ms |  |
| 20 | snapshot | **PASS** | 1ad1fde9937546c0 (39 nodes) -> 01_azkar_tab.png |  |
| 21 | assert_screen | **PASS** | marker=كل الأذكار (39 nodes, sig=1ad1fde9937546c0) |  |
| 22 | tap_text | **PASS** | tap 'أذكار الصباح' @ (795,489) |  |
| 23 | sleep | **PASS** | slept 3000ms |  |
| 24 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 25 | sleep | **PASS** | slept 1200ms |  |
| 26 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 02_reader.png |  |
| 27 | probe | **PASS** | probe found: إضافة |  |
| 28 | probe_clickables | **FAIL** | ValueError: too many values to unpack (expected 2, got 3) | logcat/fail_28_probe_clickables.txt, shots/28_probe_clickables_FAIL.png |
| 29 | capture_longest | **PASS** | dhikr_text=1 / 29 أعوذ باللّه من الشّيطان الرّجيم ﴿اللّه لا إلٰه إلّا ه… (362 chars) |  |
| 30 | logcat_mark | **PASS** | logcat/reader.txt |  |
| 31 | tap_unlabeled_clickable | **PASS** | (optional) ValueError: too many values to unpack (expected 2, got 3) | logcat/fail_31_tap_unlabeled_clickable.txt, shots/31_tap_unlabeled_clickable_FAIL.png |
| 32 | sleep | **PASS** | slept 1500ms |  |
| 33 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 03_after_tap0.png |  |
| 34 | tap_unlabeled_clickable | **PASS** | (optional) ValueError: too many values to unpack (expected 2, got 3) | logcat/fail_34_tap_unlabeled_clickable.txt, shots/34_tap_unlabeled_clickable_FAIL.png |
| 35 | sleep | **PASS** | slept 1500ms |  |
| 36 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 04_after_tap1.png |  |
| 37 | logcat_mark | **PASS** | logcat/stars_tapped.txt |  |
| 38 | tap_text | **FAIL** | LookupError: لا عنصر يحتوي 'المزيد' (text/desc) | logcat/fail_38_tap_text.txt, shots/38_tap_text_FAIL.png |
| 39 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 40 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 41 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 42 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 43 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 44 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 45 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 46 | probe | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 47 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |
| 48 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text) |  |

## FAIL
- **28 probe_clickables**: ValueError: too many values to unpack (expected 2, got 3)
- **38 tap_text**: LookupError: لا عنصر يحتوي 'المزيد' (text/desc)

## BLOCKED
- **39 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **40 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **41 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **42 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **43 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **44 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **45 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **46 probe**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **47 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
- **48 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 38 (tap_text)
