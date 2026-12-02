# QA run

run_id: 46781212248
request: manual
scenario: r19a-f11-remove-fail-closed
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 81 · pass 32 · fail 3 · blocked 46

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
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=70550940ed1fe70d) |  |
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | shell | **PASS** | [id] rc=0 uid=0(root) gid=0(root) groups=0(root),1004(input),1007(log),1011(adb),1015(sdcard_rw),1028(sdcard_r),1078(ext_data_rw),1079(ext_obb_rw),3001(net_bt_a |  |
| 17 | assert_shell_contains | **PASS** | 'uid=0' ظاهر ✓ في 'id' |  |
| 18 | shell | **PASS** | [appuid] rc=0 USER           PID  PPID        VSZ    RSS WCHAN            ADDR S NAME                        |  |
| 19 | tap_tab | **PASS** | tap 'المزيد' @ (105,1460) |  |
| 20 | sleep | **PASS** | slept 2500ms |  |
| 21 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 22 | sleep | **PASS** | slept 800ms |  |
| 23 | tap_text | **PASS** | tap 'المفضلة' @ (360,1052) |  |
| 24 | sleep | **PASS** | slept 2500ms |  |
| 25 | dismiss_tips | **PASS** | no tips |  |
| 26 | sleep | **PASS** | slept 800ms |  |
| 27 | dump | **PASS** | ui/a1_favorites_before.xml (20 nodes) |  |
| 28 | shot | **PASS** | shots/a1_favorites_before.png |  |
| 29 | capture_longest | **PASS** | first_card=أذكار الصباح أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ … (525 chars) |  |
| 30 | prefs_snapshot | **PASS** | snapshot before: sha=f0ebb482c14a favorites=9 items=85 counts_sum=0 stat=(660) |  |
| 31 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 32 | logcat_mark | **PASS** | logcat/before_fail_tap.txt |  |
| 33 | shell | **FAIL** | RuntimeError: أمر shell فشل (rc=1): stat: Needs 1 argument (see "stat --help") | logcat/fail_33_mode0.txt, shots/33_mode0_FAIL.png |
| 34 | shell | **FAIL** | RuntimeError: أمر shell فشل (rc=1): chmod: Need 2 arguments (see "chmod --help") | logcat/fail_34_inject.txt, shots/34_inject_FAIL.png |
| 35 | assert_shell_contains | **FAIL** | AssertionError: 'dr-xr-xr-x' غير موجود في 'inject': chmod: Need 2 arguments (see "chmod --help") | logcat/fail_35_inject.txt, shots/35_inject_FAIL.png |
| 36 | shell | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 37 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 38 | tap_desc | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 39 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 40 | assert_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 41 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 42 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 43 | assert_var_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 44 | assert_prefs_same | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 45 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 46 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 47 | shell | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 48 | assert_shell_contains | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 49 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 50 | prefs_snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 51 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 52 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 53 | tap_desc | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 54 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 55 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 56 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 57 | assert_prefs_differs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 58 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 59 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 60 | force_stop | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 61 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 62 | launch | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 63 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 64 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 65 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 66 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 67 | tap_tab | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 68 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 69 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 70 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 71 | tap_text | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 72 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 73 | dismiss_tips | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 74 | sleep | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 75 | dump | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 76 | shot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 77 | prefs_snapshot | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 78 | assert_prefs_same | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 79 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 80 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |
| 81 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains) |  |

## FAIL
- **33 shell**: RuntimeError: أمر shell فشل (rc=1): stat: Needs 1 argument (see "stat --help")
- **34 shell**: RuntimeError: أمر shell فشل (rc=1): chmod: Need 2 arguments (see "chmod --help")
- **35 assert_shell_contains**: AssertionError: 'dr-xr-xr-x' غير موجود في 'inject': chmod: Need 2 arguments (see "chmod --help")

## BLOCKED
- **36 shell**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **37 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **38 tap_desc**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **39 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **40 assert_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **41 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **42 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **43 assert_var_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **44 assert_prefs_same**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **45 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **46 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **47 shell**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **48 assert_shell_contains**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **49 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **50 prefs_snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **51 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **52 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **53 tap_desc**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **54 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **55 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **56 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **57 assert_prefs_differs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **58 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **59 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **60 force_stop**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **61 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **62 launch**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **63 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **64 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **65 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **66 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **67 tap_tab**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **68 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **69 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **70 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **71 tap_text**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **72 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **73 dismiss_tips**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **74 sleep**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **75 dump**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **76 shot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **77 prefs_snapshot**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **78 assert_prefs_same**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **79 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **80 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
- **81 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 35 (assert_shell_contains)
