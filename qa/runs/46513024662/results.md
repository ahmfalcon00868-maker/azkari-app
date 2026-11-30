# QA run

run_id: 46513024662
request: r10-core-navigation
scenario: r10-core-navigation
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: FAIL** — steps 81 · pass 48 · fail 13 · blocked 20

| # | action | status | detail | evidence |
|---|--------|--------|--------|----------|
| 1 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 2 | sleep | **PASS** | slept 9000ms |  |
| 3 | snapshot | **PASS** | 20ba5d2fc89ddf97 (18 nodes) -> 01_welcome.png |  |
| 4 | assert_screen | **PASS** | marker=أهلاً بك (18 nodes, sig=20ba5d2fc89ddf97) |  |
| 5 | tap_text | **PASS** | tap 'متابعة' @ (540,1790) |  |
| 6 | sleep | **PASS** | slept 3000ms |  |
| 7 | snapshot | **PASS** | 1f63ea97eb904a02 (14 nodes) -> 02_reminder_style.png |  |
| 8 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع 1f63ea97eb904a02) — الضغط لم يُنتج انتقالًا | logcat/fail_08_assert_changed.txt, shots/08_assert_changed_FAIL.png |
| 9 | assert_screen | **PASS** | marker=طريقة التذكير (14 nodes, sig=1f63ea97eb904a02) |  |
| 10 | tap_text | **PASS** | tap 'مركز الإشعارات' @ (540,495) |  |
| 11 | sleep | **PASS** | slept 2500ms |  |
| 12 | snapshot | **PASS** | 87c41106d5fbc216 (20 nodes) -> 03_frequency_dialog.png |  |
| 13 | assert_screen | **PASS** | marker=معدل تكرار التذكير (20 nodes, sig=87c41106d5fbc216) |  |
| 14 | tap_text | **PASS** | tap 'متوازن' @ (540,1504) |  |
| 15 | sleep | **PASS** | slept 2500ms |  |
| 16 | snapshot | **PASS** | ee0cc4d1e44e63b8 (15 nodes) -> 04_after_frequency.png |  |
| 17 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع ee0cc4d1e44e63b8) — الضغط لم يُنتج انتقالًا | logcat/fail_17_assert_changed.txt, shots/17_assert_changed_FAIL.png |
| 18 | tap_text | **PASS** | tap 'متابعة' @ (540,1599) |  |
| 19 | tap_text | **PASS** | tap 'تم' @ (262,1448) |  |
| 20 | sleep | **PASS** | slept 4000ms |  |
| 21 | snapshot | **PASS** | 41219b0bc695e2df (44 nodes) -> 05_home_with_tour.png |  |
| 22 | assert_screen | **PASS** | marker=المهام اليومية (44 nodes, sig=41219b0bc695e2df) |  |
| 23 | tap_text | **PASS** | tap 'تخطي' @ (903,2002) |  |
| 24 | sleep | **PASS** | slept 1500ms |  |
| 25 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 06_home_after_tour.png |  |
| 26 | assert_not_text | **PASS** | absent 'تخطي' ✓ |  |
| 27 | tap_text | **PASS** | tap 'القرآن' @ (734,2215) |  |
| 28 | sleep | **PASS** | slept 2500ms |  |
| 29 | snapshot | **PASS** | f5b0c1dfbd7a918e (48 nodes) -> 07_tab_quran.png |  |
| 30 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا | logcat/fail_30_assert_changed.txt, shots/30_assert_changed_FAIL.png |
| 31 | assert_screen | **PASS** | marker=السور (48 nodes, sig=f5b0c1dfbd7a918e) |  |
| 32 | tap_text | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 33 | sleep | **PASS** | slept 2500ms |  |
| 34 | snapshot | **PASS** | f5b0c1dfbd7a918e (48 nodes) -> 08_tab_azkar.png |  |
| 35 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا | logcat/fail_35_assert_changed.txt, shots/35_assert_changed_FAIL.png |
| 36 | assert_screen | **FAIL** | AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: كل الأذكار, أذكار الصباح / الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحميل التلاوات بدون | logcat/fail_36_assert_screen.txt, shots/36_assert_screen_FAIL.png |
| 37 | tap_text | **PASS** | tap 'السبحة' @ (346,2215) |  |
| 38 | sleep | **PASS** | slept 2500ms |  |
| 39 | snapshot | **PASS** | f5b0c1dfbd7a918e (48 nodes) -> 09_tab_tasbih.png |  |
| 40 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا | logcat/fail_40_assert_changed.txt, shots/40_assert_changed_FAIL.png |
| 41 | assert_screen | **FAIL** | AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: تصفير, سبحان / الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحميل التلاوات بدون نت / السور  | logcat/fail_41_assert_screen.txt, shots/41_assert_screen_FAIL.png |
| 42 | tap_text | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 43 | sleep | **PASS** | slept 2500ms |  |
| 44 | snapshot | **PASS** | f5b0c1dfbd7a918e (48 nodes) -> 10_tab_more.png |  |
| 45 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا | logcat/fail_45_assert_changed.txt, shots/45_assert_changed_FAIL.png |
| 46 | assert_screen | **FAIL** | AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: الإعدادات, المفضلة / الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحميل التلاوات بدون نت /  | logcat/fail_46_assert_screen.txt, shots/46_assert_screen_FAIL.png |
| 47 | tap_text | **PASS** | tap 'الرئيسية' @ (927,2215) |  |
| 48 | sleep | **PASS** | slept 2500ms |  |
| 49 | snapshot | **PASS** | f5b0c1dfbd7a918e (48 nodes) -> 11_tab_home_again.png |  |
| 50 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا | logcat/fail_50_assert_changed.txt, shots/50_assert_changed_FAIL.png |
| 51 | assert_screen | **FAIL** | AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: المهام اليومية, الإنجازات, أذكار المساء / الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحمي | logcat/fail_51_assert_screen.txt, shots/51_assert_screen_FAIL.png |
| 52 | logcat_mark | **PASS** | logcat/tabs_done.txt |  |
| 53 | tap_text | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 54 | sleep | **PASS** | slept 2000ms |  |
| 55 | snapshot | **PASS** | f5b0c1dfbd7a918e (48 nodes) -> 12_more_before_back.png |  |
| 56 | back | **PASS** | back |  |
| 57 | sleep | **PASS** | slept 2000ms |  |
| 58 | snapshot | **PASS** | adc9b6ffc7bbb505 (33 nodes) -> 13_after_back.png |  |
| 59 | assert_changed | **FAIL** | AssertionError: الشاشة لم تتغيّر (نفس التوقيع adc9b6ffc7bbb505) — الضغط لم يُنتج انتقالًا | logcat/fail_59_assert_changed.txt, shots/59_assert_changed_FAIL.png |
| 60 | assert_running | **PASS** | com.flc.azkari pid=4339 |  |
| 61 | tap_text | **FAIL** | LookupError: لا عنصر يحتوي 'القرآن' (text/desc) | logcat/fail_61_tap_text.txt, shots/61_tap_text_FAIL.png |
| 62 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 63 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 64 | assert_changed | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 65 | assert_screen | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 66 | back | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 67 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 68 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 69 | assert_screen | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 70 | assert_running | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 71 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 72 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 73 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 74 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 75 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 76 | assert_running | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 77 | snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 78 | assert_changed | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 79 | assert_screen | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 80 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |
| 81 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text) |  |

## FAIL
- **8 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع 1f63ea97eb904a02) — الضغط لم يُنتج انتقالًا
- **17 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع ee0cc4d1e44e63b8) — الضغط لم يُنتج انتقالًا
- **30 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا
- **35 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا
- **36 assert_screen**: AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: كل الأذكار, أذكار الصباح | الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحميل التلاوات بدون نت / السور (114)
علامة التبويب 1 من 3 / الأجزاء (30)
علامة التبويب 2 من 3 / الآيات
علامة التبويب 3 من 3 / 1
سُورَةُ ٱلْفَاتِحَةِ
مكية • 7 آية / 2
سُورَةُ البَقَرَةِ
مدنية • 286 آية
- **40 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا
- **41 assert_screen**: AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: تصفير, سبحان | الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحميل التلاوات بدون نت / السور (114)
علامة التبويب 1 من 3 / الأجزاء (30)
علامة التبويب 2 من 3 / الآيات
علامة التبويب 3 من 3 / 1
سُورَةُ ٱلْفَاتِحَةِ
مكية • 7 آية / 2
سُورَةُ البَقَرَةِ
مدنية • 286 آية
- **45 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا
- **46 assert_screen**: AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: الإعدادات, المفضلة | الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحميل التلاوات بدون نت / السور (114)
علامة التبويب 1 من 3 / الأجزاء (30)
علامة التبويب 2 من 3 / الآيات
علامة التبويب 3 من 3 / 1
سُورَةُ ٱلْفَاتِحَةِ
مكية • 7 آية / 2
سُورَةُ البَقَرَةِ
مدنية • 286 آية
- **50 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع f5b0c1dfbd7a918e) — الضغط لم يُنتج انتقالًا
- **51 assert_screen**: AssertionError: لا علامة مميزة للشاشة. المطلوب أحد: المهام اليومية, الإنجازات, أذكار المساء | الظاهر: القرآن الكريم (بدون نت) / الانتقال للعلامة المرجعية / تحميل التلاوات بدون نت / السور (114)
علامة التبويب 1 من 3 / الأجزاء (30)
علامة التبويب 2 من 3 / الآيات
علامة التبويب 3 من 3 / 1
سُورَةُ ٱلْفَاتِحَةِ
مكية • 7 آية / 2
سُورَةُ البَقَرَةِ
مدنية • 286 آية
- **59 assert_changed**: AssertionError: الشاشة لم تتغيّر (نفس التوقيع adc9b6ffc7bbb505) — الضغط لم يُنتج انتقالًا
- **61 tap_text**: LookupError: لا عنصر يحتوي 'القرآن' (text/desc)

## BLOCKED
- **62 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **63 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **64 assert_changed**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **65 assert_screen**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **66 back**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **67 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **68 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **69 assert_screen**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **70 assert_running**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **71 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **72 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **73 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **74 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **75 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **76 assert_running**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **77 snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **78 assert_changed**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **79 assert_screen**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **80 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
- **81 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 61 (tap_text)
