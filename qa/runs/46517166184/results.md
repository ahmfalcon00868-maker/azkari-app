# QA run

run_id: 46517166184
request: r11-persistence
scenario: r11-persistence
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: FAIL** — steps 66 · pass 65 · fail 1 · blocked 0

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
| 12 | tap_text | **PASS** | tap 'تخطي' @ (903,2002) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 01_home_start.png |  |
| 15 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 16 | logcat_mark | **PASS** | logcat/home_start.txt |  |
| 17 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 02_tasks_before.png |  |
| 18 | tap_text | **PASS** | tap 'أذكار الصباح' @ (540,1433) |  |
| 19 | sleep | **PASS** | slept 3500ms |  |
| 20 | snapshot | **PASS** | b90ea7e95f803419 (28 nodes) -> 03_after_task_tap.png |  |
| 21 | back | **PASS** | back |  |
| 22 | sleep | **PASS** | slept 2500ms |  |
| 23 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 24 | sleep | **PASS** | slept 2500ms |  |
| 25 | snapshot | **PASS** | f7813aa55faf4da4 (37 nodes) -> 04_home_after_task.png |  |
| 26 | probe | **PASS** | probe found: مكتمل, تم |  |
| 27 | logcat_mark | **PASS** | logcat/tasks.txt |  |
| 28 | tap_text | **PASS** | tap 'السبحة' @ (346,2215) |  |
| 29 | sleep | **PASS** | slept 2500ms |  |
| 30 | snapshot | **PASS** | cb70b4e187f9eba5 (41 nodes) -> 05_tasbih_before.png |  |
| 31 | assert_screen | **PASS** | marker=السبحة الإلكترونية (41 nodes, sig=cb70b4e187f9eba5) |  |
| 32 | capture_text | **PASS** | tasbih_before=0 |  |
| 33 | tap_regex | **PASS** | tap '0 / / 33' @ (540,1464) |  |
| 34 | sleep | **PASS** | slept 700ms |  |
| 35 | tap_regex | **PASS** | tap '0 / / 33' @ (540,1464) |  |
| 36 | sleep | **PASS** | slept 700ms |  |
| 37 | tap_regex | **PASS** | tap '0 / / 33' @ (540,1464) |  |
| 38 | sleep | **PASS** | slept 1200ms |  |
| 39 | snapshot | **PASS** | cb70b4e187f9eba5 (41 nodes) -> 06_tasbih_after_taps.png |  |
| 40 | capture_text | **PASS** | tasbih_after=0 |  |
| 41 | logcat_mark | **PASS** | logcat/tasbih_taps.txt |  |
| 42 | logcat_mark | **PASS** | logcat/before_force_stop.txt |  |
| 43 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 44 | sleep | **PASS** | slept 1500ms |  |
| 45 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 46 | sleep | **PASS** | slept 9000ms |  |
| 47 | assert_running | **PASS** | com.flc.azkari pid=6487 |  |
| 48 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 07_home_after_restart.png |  |
| 49 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 50 | logcat_mark | **PASS** | logcat/after_restart.txt |  |
| 51 | tap_text | **PASS** | tap 'السبحة' @ (346,2215) |  |
| 52 | sleep | **PASS** | slept 2500ms |  |
| 53 | snapshot | **PASS** | 9c193230b9727474 (42 nodes) -> 08_tasbih_after_restart.png |  |
| 54 | assert_screen | **PASS** | marker=السبحة الإلكترونية (42 nodes, sig=9c193230b9727474) |  |
| 55 | capture_text | **PASS** | tasbih_restart=0 |  |
| 56 | assert_var | **PASS** | tasbih_after=0 محفوظة ✓ |  |
| 57 | tap_text | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 58 | sleep | **PASS** | slept 2500ms |  |
| 59 | snapshot | **PASS** | 9c193230b9727474 (42 nodes) -> 09_more.png |  |
| 60 | tap_text | **FAIL** | LookupError: لا عنصر يحتوي 'المفضلة' (text/desc) | logcat/fail_60_tap_text.txt, shots/60_tap_text_FAIL.png |
| 61 | sleep | **PASS** | slept 2500ms |  |
| 62 | snapshot | **PASS** | 9c193230b9727474 (42 nodes) -> 10_favorites.png |  |
| 63 | assert_running | **PASS** | com.flc.azkari pid=6487 |  |
| 64 | logcat_mark | **PASS** | logcat/favorites.txt |  |
| 65 | assert_no_crash | **PASS** | no crash ✓ |  |
| 66 | logcat_mark | **PASS** | logcat/final.txt |  |

## FAIL
- **60 tap_text**: LookupError: لا عنصر يحتوي 'المفضلة' (text/desc)
