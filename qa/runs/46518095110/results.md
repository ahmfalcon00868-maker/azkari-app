# QA run

run_id: 46518095110
request: r11b-persistence
scenario: r11b-persistence
api: 34
source build_apk run: 46431282362
apk sha256: 993f04025a67597870d68ac6e0054371a870c427d6bb6fadc23b08a7586714bc

**result: PASS** — steps 62 · pass 62 · fail 0 · blocked 0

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
| 14 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 01_home_clean.png |  |
| 15 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 16 | logcat_mark | **PASS** | logcat/home_clean.txt |  |
| 17 | tap_text | **PASS** | tap 'السبحة' @ (346,2215) |  |
| 18 | sleep | **PASS** | slept 2500ms |  |
| 19 | dismiss_tips | **PASS** | dismissed 2 tip(s) |  |
| 20 | sleep | **PASS** | slept 1500ms |  |
| 21 | snapshot | **PASS** | a6d4d92074a03130 (36 nodes) -> 02_tasbih_ready.png |  |
| 22 | assert_screen | **PASS** | marker=السبحة الإلكترونية (36 nodes, sig=a6d4d92074a03130) |  |
| 23 | capture_text | **PASS** | tasbih_before=0 |  |
| 24 | tap_regex | **PASS** | tap '0 / / 33' @ (540,1464) |  |
| 25 | sleep | **PASS** | slept 900ms |  |
| 26 | tap_regex | **PASS** | tap '1 / / 33' @ (540,1464) |  |
| 27 | sleep | **PASS** | slept 900ms |  |
| 28 | tap_regex | **PASS** | tap '2 / / 33' @ (540,1464) |  |
| 29 | sleep | **PASS** | slept 1200ms |  |
| 30 | snapshot | **PASS** | e00b04f86379ddd7 (36 nodes) -> 03_tasbih_after_taps.png |  |
| 31 | capture_text | **PASS** | tasbih_after=3 |  |
| 32 | assert_var_differs | **PASS** | tasbih_before: 0 -> 3 (تغيّر فعليًا) |  |
| 33 | logcat_mark | **PASS** | logcat/tasbih_taps.txt |  |
| 34 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 35 | sleep | **PASS** | slept 1500ms |  |
| 36 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 37 | sleep | **PASS** | slept 9000ms |  |
| 38 | assert_running | **PASS** | com.flc.azkari pid=5348 |  |
| 39 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 40 | sleep | **PASS** | slept 1000ms |  |
| 41 | snapshot | **PASS** | f7813aa55faf4da4 (38 nodes) -> 04_home_after_restart.png |  |
| 42 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=f7813aa55faf4da4) |  |
| 43 | tap_text | **PASS** | tap 'السبحة' @ (346,2215) |  |
| 44 | sleep | **PASS** | slept 2500ms |  |
| 45 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 46 | sleep | **PASS** | slept 1200ms |  |
| 47 | snapshot | **PASS** | e00b04f86379ddd7 (36 nodes) -> 05_tasbih_after_restart.png |  |
| 48 | capture_text | **PASS** | tasbih_restart=3 |  |
| 49 | assert_var | **PASS** | tasbih_after=3 محفوظة ✓ |  |
| 50 | logcat_mark | **PASS** | logcat/after_restart.txt |  |
| 51 | tap_text | **PASS** | tap 'المزيد' @ (152,2215) |  |
| 52 | sleep | **PASS** | slept 2500ms |  |
| 53 | dismiss_tips | **PASS** | no tips |  |
| 54 | sleep | **PASS** | slept 1000ms |  |
| 55 | snapshot | **PASS** | 50a39dda4e7fe87b (41 nodes) -> 06_more.png |  |
| 56 | assert_screen | **PASS** | marker=العبادات اليومية (41 nodes, sig=50a39dda4e7fe87b) |  |
| 57 | tap_text | **PASS** | tap 'المفضلة' @ (540,1440) |  |
| 58 | sleep | **PASS** | slept 2500ms |  |
| 59 | snapshot | **PASS** | 454867513813d485 (18 nodes) -> 07_favorites.png |  |
| 60 | assert_running | **PASS** | com.flc.azkari pid=5348 |  |
| 61 | assert_no_crash | **PASS** | no crash ✓ |  |
| 62 | logcat_mark | **PASS** | logcat/final.txt |  |
