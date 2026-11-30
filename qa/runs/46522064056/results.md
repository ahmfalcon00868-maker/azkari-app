# QA run

run_id: 46522064056
request: r12b-favorites-add
scenario: r12b-favorites-add
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: FAIL** — steps 43 · pass 40 · fail 1 · blocked 2

| # | action | status | detail | evidence |
|---|--------|--------|--------|----------|
| 1 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 2 | sleep | **PASS** | slept 9000ms |  |
| 3 | tap_text | **PASS** | tap 'متابعة' @ (540,1758) |  |
| 4 | sleep | **PASS** | slept 3000ms |  |
| 5 | tap_text | **PASS** | tap 'مركز الإشعارات' @ (540,430) |  |
| 6 | sleep | **PASS** | slept 2500ms |  |
| 7 | tap_text | **PASS** | tap 'متوازن' @ (540,1472) |  |
| 8 | sleep | **PASS** | slept 2500ms |  |
| 9 | tap_text | **PASS** | tap 'متابعة' @ (540,1566) |  |
| 10 | tap_text | **PASS** | tap 'تم' @ (262,1526) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1200ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 15 | tap_text | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 16 | sleep | **PASS** | slept 2500ms |  |
| 17 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 18 | sleep | **PASS** | slept 1200ms |  |
| 19 | tap_text | **PASS** | tap 'أذكار الصباح' @ (795,424) |  |
| 20 | sleep | **PASS** | slept 3000ms |  |
| 21 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 22 | sleep | **PASS** | slept 1200ms |  |
| 23 | snapshot | **PASS** | 48aac92511a7f6fa (29 nodes) -> 01_reader.png |  |
| 24 | probe_clickables | **PASS** | 2 unlabeled clickables: #0 @(133,448) Button / #1 @(133,1656) Button |  |
| 25 | capture_longest | **PASS** | dhikr_text=1 / 29 أعوذ باللّه من الشّيطان الرّجيم ﴿اللّه لا إلٰه إلّا ه… (362 chars) |  |
| 26 | logcat_mark | **PASS** | logcat/reader.txt |  |
| 27 | tap_unlabeled_clickable | **PASS** | tap 'unlabeled#1' @ (133,1656) |  |
| 28 | sleep | **PASS** | slept 1500ms |  |
| 29 | snapshot | **PASS** | 48aac92511a7f6fa (29 nodes) -> 02_after_star.png |  |
| 30 | back | **PASS** | back |  |
| 31 | sleep | **PASS** | slept 2000ms |  |
| 32 | snapshot | **PASS** | 1ad1fde9937546c0 (38 nodes) -> 03_back_to_azkar_tab.png |  |
| 33 | tap_text | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 34 | sleep | **PASS** | slept 2500ms |  |
| 35 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 36 | sleep | **PASS** | slept 1000ms |  |
| 37 | tap_text | **PASS** | tap 'المفضلة' @ (540,1375) |  |
| 38 | sleep | **PASS** | slept 2500ms |  |
| 39 | snapshot | **PASS** | 454867513813d485 (17 nodes) -> 04_favorites.png |  |
| 40 | probe | **PASS** | probe found: اضغط القلب |  |
| 41 | assert_var_text | **FAIL** | AssertionError: 'dhikr_text' غير موجود على الشاشة (المحفوظ: 1 / 29 أعوذ باللّه من الشّيطان الرّجيم ﴿اللّه لا إ…) | logcat/fail_41_assert_var_text.txt, shots/41_assert_var_text_FAIL.png |
| 42 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 41 (assert_var_text) |  |
| 43 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 41 (assert_var_text) |  |

## FAIL
- **41 assert_var_text**: AssertionError: 'dhikr_text' غير موجود على الشاشة (المحفوظ: 1 / 29 أعوذ باللّه من الشّيطان الرّجيم ﴿اللّه لا إ…)

## BLOCKED
- **42 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 41 (assert_var_text)
- **43 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 41 (assert_var_text)
