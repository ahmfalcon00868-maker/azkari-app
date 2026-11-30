# QA run

run_id: 46515612698
request: r10c-core-navigation
scenario: r10c-core-navigation
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 129 · pass 129 · fail 0 · blocked 0

| # | action | status | detail | evidence |
|---|--------|--------|--------|----------|
| 1 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 2 | sleep | **PASS** | slept 9000ms |  |
| 3 | snapshot | **PASS** | 20ba5d2fc89ddf97 (18 nodes) -> 01_welcome.png |  |
| 4 | assert_screen | **PASS** | marker=أهلاً بك (18 nodes, sig=20ba5d2fc89ddf97) |  |
| 5 | mark | **PASS** | baseline=20ba5d2fc89ddf97 (18 nodes) |  |
| 6 | tap_text | **PASS** | tap 'متابعة' @ (540,1790) |  |
| 7 | sleep | **PASS** | slept 3000ms |  |
| 8 | assert_changed | **PASS** | changed 20ba5d2fc89ddf97 -> 1f63ea97eb904a02 (14 nodes) |  |
| 9 | snapshot | **PASS** | 1f63ea97eb904a02 (14 nodes) -> 02_reminder_style.png |  |
| 10 | assert_screen | **PASS** | marker=طريقة التذكير (14 nodes, sig=1f63ea97eb904a02) |  |
| 11 | mark | **PASS** | baseline=1f63ea97eb904a02 (14 nodes) |  |
| 12 | tap_text | **PASS** | tap 'مركز الإشعارات' @ (540,495) |  |
| 13 | sleep | **PASS** | slept 2500ms |  |
| 14 | assert_changed | **PASS** | changed 1f63ea97eb904a02 -> 87c41106d5fbc216 (20 nodes) |  |
| 15 | snapshot | **PASS** | 87c41106d5fbc216 (20 nodes) -> 03_frequency_dialog.png |  |
| 16 | assert_screen | **PASS** | marker=معدل تكرار التذكير (20 nodes, sig=87c41106d5fbc216) |  |
| 17 | mark | **PASS** | baseline=87c41106d5fbc216 (20 nodes) |  |
| 18 | tap_text | **PASS** | tap 'متوازن' @ (540,1504) |  |
| 19 | sleep | **PASS** | slept 2500ms |  |
| 20 | assert_changed | **PASS** | changed 87c41106d5fbc216 -> ee0cc4d1e44e63b8 (15 nodes) |  |
| 21 | snapshot | **PASS** | ee0cc4d1e44e63b8 (15 nodes) -> 04_after_frequency.png |  |
| 22 | tap_text | **PASS** | tap 'متابعة' @ (540,1599) |  |
| 23 | tap_text | **PASS** | tap 'تم' @ (262,1558) |  |
| 24 | sleep | **PASS** | slept 4000ms |  |
| 25 | snapshot | **PASS** | 41219b0bc695e2df (44 nodes) -> 05_home_with_tour.png |  |
| 26 | assert_screen | **PASS** | marker=المهام اليومية (44 nodes, sig=41219b0bc695e2df) |  |
| 27 | tap_text | **PASS** | tap 'تخطي' @ (903,2002) |  |
| 28 | sleep | **PASS** | slept 1500ms |  |
| 29 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 06_home_after_tour.png |  |
| 30 | assert_not_text | **PASS** | absent 'تخطي' ✓ |  |
| 31 | logcat_mark | **PASS** | logcat/tour_done.txt |  |
| 32 | mark | **PASS** | baseline=f7813aa55faf4da4 (38 nodes) |  |
| 33 | tap_text | **PASS** | tap 'القرآن' @ (734,2215) |  |
| 34 | sleep | **PASS** | slept 2500ms |  |
| 35 | assert_changed | **PASS** | changed f7813aa55faf4da4 -> f5b0c1dfbd7a918e (48 nodes) |  |
| 36 | snapshot | **PASS** | f5b0c1dfbd7a918e (48 nodes) -> 07_tab_quran.png |  |
| 37 | assert_screen | **PASS** | marker=السور (48 nodes, sig=f5b0c1dfbd7a918e) |  |
| 38 | probe | **PASS** | probe found: تخطي, التالي |  |
| 39 | tap_text | **PASS** | tap 'تخطي' @ (903,731) |  |
| 40 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إغلاق' (text/desc) | logcat/fail_40_tap_text.txt, shots/40_tap_text_FAIL.png |
| 41 | sleep | **PASS** | slept 1200ms |  |
| 42 | logcat_mark | **PASS** | logcat/tab__.txt |  |
| 43 | mark | **PASS** | baseline=9a5892d47aedc63e (42 nodes) |  |
| 44 | tap_text | **PASS** | tap 'الأذكار' @ (540,2215) |  |
| 45 | sleep | **PASS** | slept 2500ms |  |
| 46 | assert_changed | **PASS** | changed 9a5892d47aedc63e -> 1ad1fde9937546c0 (39 nodes) |  |
| 47 | snapshot | **PASS** | 1ad1fde9937546c0 (39 nodes) -> 08_tab_azkar.png |  |
| 48 | assert_screen | **PASS** | marker=كل الأذكار (39 nodes, sig=1ad1fde9937546c0) |  |
| 49 | probe | **PASS** | probe none of: تخطي, التالي, إغلاق, تم |  |
| 50 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text/desc) | logcat/fail_50_tap_text.txt, shots/50_tap_text_FAIL.png |
| 51 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إغلاق' (text/desc) | logcat/fail_51_tap_text.txt, shots/51_tap_text_FAIL.png |
| 52 | sleep | **PASS** | slept 1200ms |  |
| 53 | logcat_mark | **PASS** | logcat/tab__.txt |  |
| 54 | mark | **PASS** | baseline=1ad1fde9937546c0 (39 nodes) |  |
| 55 | tap_text | **PASS** | tap 'السبحة' @ (346,2215) |  |
| 56 | sleep | **PASS** | slept 2500ms |  |
| 57 | assert_changed | **PASS** | changed 1ad1fde9937546c0 -> a6d4d92074a03130 (36 nodes) |  |
| 58 | snapshot | **PASS** | a6d4d92074a03130 (36 nodes) -> 09_tab_tasbih.png |  |
| 59 | assert_screen | **PASS** | marker=تصفير (36 nodes, sig=a6d4d92074a03130) |  |
| 60 | probe | **PASS** | probe none of: تخطي, التالي, إغلاق, تم |  |
| 61 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text/desc) | logcat/fail_61_tap_text.txt, shots/61_tap_text_FAIL.png |
| 62 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إغلاق' (text/desc) | logcat/fail_62_tap_text.txt, shots/62_tap_text_FAIL.png |
| 63 | sleep | **PASS** | slept 1200ms |  |
| 64 | logcat_mark | **PASS** | logcat/tab__.txt |  |
| 65 | mark | **PASS** | baseline=a6d4d92074a03130 (36 nodes) |  |
| 66 | tap_text | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 67 | sleep | **PASS** | slept 2500ms |  |
| 68 | assert_changed | **PASS** | changed a6d4d92074a03130 -> 50a39dda4e7fe87b (41 nodes) |  |
| 69 | snapshot | **PASS** | 50a39dda4e7fe87b (41 nodes) -> 10_tab_more.png |  |
| 70 | assert_screen | **PASS** | marker=الإعدادات (41 nodes, sig=50a39dda4e7fe87b) |  |
| 71 | probe | **PASS** | probe none of: تخطي, التالي, إغلاق, تم |  |
| 72 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text/desc) | logcat/fail_72_tap_text.txt, shots/72_tap_text_FAIL.png |
| 73 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إغلاق' (text/desc) | logcat/fail_73_tap_text.txt, shots/73_tap_text_FAIL.png |
| 74 | sleep | **PASS** | slept 1200ms |  |
| 75 | logcat_mark | **PASS** | logcat/tab__.txt |  |
| 76 | mark | **PASS** | baseline=50a39dda4e7fe87b (41 nodes) |  |
| 77 | tap_text | **PASS** | tap 'الرئيسية' @ (927,2215) |  |
| 78 | sleep | **PASS** | slept 2500ms |  |
| 79 | assert_changed | **PASS** | changed 50a39dda4e7fe87b -> f7813aa55faf4da4 (38 nodes) |  |
| 80 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 11_tab_home.png |  |
| 81 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 82 | probe | **PASS** | probe found: تم |  |
| 83 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'تخطي' (text/desc) | logcat/fail_83_tap_text.txt, shots/83_tap_text_FAIL.png |
| 84 | tap_text | **PASS** | (optional) LookupError: لا عنصر يحتوي 'إغلاق' (text/desc) | logcat/fail_84_tap_text.txt, shots/84_tap_text_FAIL.png |
| 85 | sleep | **PASS** | slept 1200ms |  |
| 86 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 12_before_back.png |  |
| 87 | probe_foreground | **PASS** | focus: mCurrentFocus=Window{12fd395 u0 com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity} |  |
| 88 | mark | **PASS** | baseline=f7813aa55faf4da4 (38 nodes) |  |
| 89 | back | **PASS** | back |  |
| 90 | sleep | **PASS** | slept 2500ms |  |
| 91 | assert_changed | **PASS** | changed f7813aa55faf4da4 -> adc9b6ffc7bbb505 (33 nodes) |  |
| 92 | snapshot | **PASS** | adc9b6ffc7bbb505 (33 nodes) -> 13_after_back.png |  |
| 93 | probe_foreground | **PASS** | focus: mFocusedApp=ActivityRecord{a3edba5 u0 com.google.android.apps.nexuslauncher/.NexusLauncherActivity t7} |  |
| 94 | probe | **PASS** | probe none of: القرآن, المهام اليومية, تخطي |  |
| 95 | assert_running | **PASS** | com.flc.azkari pid=4081 |  |
| 96 | mark | **PASS** | baseline=adc9b6ffc7bbb505 (33 nodes) |  |
| 97 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 98 | sleep | **PASS** | slept 4000ms |  |
| 99 | assert_changed | **PASS** | changed adc9b6ffc7bbb505 -> f7813aa55faf4da4 (38 nodes) |  |
| 100 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 14_back_to_app.png |  |
| 101 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 102 | assert_foreground | **PASS** | foreground ✓ (mCurrentFocus=Window{7401f7d u0 com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity}) |  |
| 103 | mark | **PASS** | baseline=f7813aa55faf4da4 (38 nodes) |  |
| 104 | tap_text | **PASS** | tap 'القرآن' @ (734,2215) |  |
| 105 | sleep | **PASS** | slept 2500ms |  |
| 106 | assert_changed | **PASS** | changed f7813aa55faf4da4 -> 9a5892d47aedc63e (42 nodes) |  |
| 107 | snapshot | **PASS** | 9a5892d47aedc63e (42 nodes) -> 15_reopen_quran.png |  |
| 108 | assert_screen | **PASS** | marker=السور (42 nodes, sig=9a5892d47aedc63e) |  |
| 109 | mark | **PASS** | baseline=9a5892d47aedc63e (42 nodes) |  |
| 110 | back | **PASS** | back |  |
| 111 | sleep | **PASS** | slept 2000ms |  |
| 112 | snapshot | **PASS** | adc9b6ffc7bbb505 (33 nodes) -> 16_after_back_from_quran.png |  |
| 113 | mark | **PASS** | baseline=adc9b6ffc7bbb505 (33 nodes) |  |
| 114 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 115 | sleep | **PASS** | slept 3000ms |  |
| 116 | snapshot | **PASS** | 9a5892d47aedc63e (42 nodes) -> 17_reopened.png |  |
| 117 | assert_running | **PASS** | com.flc.azkari pid=4081 |  |
| 118 | logcat_mark | **PASS** | logcat/before_force_stop.txt |  |
| 119 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 120 | logcat_mark | **PASS** | logcat/after_force_stop.txt |  |
| 121 | mark | **PASS** | baseline=adc9b6ffc7bbb505 (33 nodes) |  |
| 122 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 123 | sleep | **PASS** | slept 9000ms |  |
| 124 | assert_running | **PASS** | com.flc.azkari pid=7616 |  |
| 125 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 16_after_relaunch.png |  |
| 126 | assert_changed | **PASS** | changed adc9b6ffc7bbb505 -> f7813aa55faf4da4 (38 nodes) |  |
| 127 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 128 | assert_no_crash | **PASS** | no crash ✓ |  |
| 129 | logcat_mark | **PASS** | logcat/final.txt |  |
