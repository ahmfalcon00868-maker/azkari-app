# QA run

run_id: 46781791280
request: manual
scenario: r19a-f11-remove-fail-closed
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 81 · pass 77 · fail 1 · blocked 3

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
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=70550940ed1fe70d) |  |
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | shell | **PASS** | [id] rc=0 uid=0(root) gid=0(root) groups=0(root),1004(input),1007(log),1011(adb),1015(sdcard_rw),1028(sdcard_r),1078(ext_data_rw),1079(ext_obb_rw),3001(net_bt_a |  |
| 17 | assert_shell_contains | **PASS** | 'uid=0' ظاهر ✓ في 'id' |  |
| 18 | shell | **PASS** | [appuid] rc=0 USER           PID ARGS                        |  |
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
| 33 | shell | **PASS** | [mode0] rc=0 771 |  |
| 34 | shell | **PASS** | [inject] rc=0 dr-xr-xr-x 2 u0_a192 u0_a192 4096 2026-12-02 00:49 /data/data/com.flc.azkari/shared_prefs |  |
| 35 | assert_shell_contains | **PASS** | 'dr-xr-xr-x' ظاهر ✓ في 'inject' |  |
| 36 | shell | **PASS** | [inject_stat] rc=0 555 u0_a192 u0_a192 /data/data/com.flc.azkari/shared_prefs |  |
| 37 | dump | **PASS** | ui/xx_after_injection.xml (20 nodes) |  |
| 38 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (106,258) |  |
| 39 | sleep | **PASS** | slept 500ms |  |
| 40 | assert_text | **PASS** | assert_text 'بقيت الذكر مفضلة' ✓ |  |
| 41 | dump | **PASS** | ui/a2_after_fail_tap.xml (21 nodes) |  |
| 42 | shot | **PASS** | shots/a2_after_fail_tap.png |  |
| 43 | assert_var_text | **PASS** | 'first_card' ظاهر ✓ (أذكار الصباح أَعُوذُ بِاللَّهِ مِنَ الشَ…) |  |
| 44 | assert_prefs_same | **PASS** | المحفوظ لم يتغيّر ✓ [before→before_same] favorites=9->9, items=85->85, counts_sum=0->0, sha f0ebb482c1->f0ebb482c1 |  |
| 45 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 46 | logcat_mark | **PASS** | logcat/after_fail_tap.txt |  |
| 47 | shell | **PASS** | [restore] rc=0 drwxrwx--x 2 u0_a192 u0_a192 4096 2026-12-02 00:49 /data/data/com.flc.azkari/shared_prefs |  |
| 48 | assert_shell_contains | **PASS** | 'drwx' ظاهر ✓ في 'restore' |  |
| 49 | sleep | **PASS** | slept 1500ms |  |
| 50 | prefs_snapshot | **PASS** | snapshot post_restore: sha=f0ebb482c14a favorites=9 items=85 counts_sum=0 stat=(660) |  |
| 51 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 52 | logcat_mark | **PASS** | logcat/before_control_tap.txt |  |
| 53 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (106,258) |  |
| 54 | sleep | **PASS** | slept 1500ms |  |
| 55 | dump | **PASS** | ui/a3_after_control_tap.xml (20 nodes) |  |
| 56 | shot | **PASS** | shots/a3_after_control_tap.png |  |
| 57 | assert_prefs_differs | **PASS** | المحفوظ تغيّر ✓ [post_restore→post_restore_diff] favorites=9->8, items=85->85, counts_sum=0->0, sha f0ebb482c1->b9c38fd91e |  |
| 58 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 59 | logcat_mark | **PASS** | logcat/after_control_tap.txt |  |
| 60 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 61 | sleep | **PASS** | slept 1500ms |  |
| 62 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 63 | sleep | **PASS** | slept 9000ms |  |
| 64 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 65 | sleep | **PASS** | slept 1500ms |  |
| 66 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 67 | tap_tab | **PASS** | tap 'المزيد' @ (105,1460) |  |
| 68 | sleep | **PASS** | slept 2500ms |  |
| 69 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 70 | sleep | **PASS** | slept 800ms |  |
| 71 | tap_text | **PASS** | tap 'المفضلة' @ (360,1052) |  |
| 72 | sleep | **PASS** | slept 2500ms |  |
| 73 | dismiss_tips | **PASS** | no tips |  |
| 74 | sleep | **PASS** | slept 800ms |  |
| 75 | dump | **PASS** | ui/a4_favorites_after_restart.xml (20 nodes) |  |
| 76 | shot | **PASS** | shots/a4_favorites_after_restart.png |  |
| 77 | prefs_snapshot | **PASS** | snapshot after_restart: sha=b9c38fd91e5d favorites=8 items=85 counts_sum=0 stat=(660) |  |
| 78 | assert_prefs_same | **FAIL** | AssertionError: لا بصمة محفوظة لـ'after_control' (prefs_snapshot name=after_control أولًا) | logcat/fail_78_assert_prefs_same.txt, shots/78_assert_prefs_same_FAIL.png |
| 79 | dump_prefs | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 78 (assert_prefs_same) |  |
| 80 | assert_no_crash | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 78 (assert_prefs_same) |  |
| 81 | logcat_mark | **BLOCKED** | محجوبة بسبب: بوّابة فاشلة: الخطوة 78 (assert_prefs_same) |  |

## FAIL
- **78 assert_prefs_same**: AssertionError: لا بصمة محفوظة لـ'after_control' (prefs_snapshot name=after_control أولًا)

## BLOCKED
- **79 dump_prefs**: محجوبة بسبب: بوّابة فاشلة: الخطوة 78 (assert_prefs_same)
- **80 assert_no_crash**: محجوبة بسبب: بوّابة فاشلة: الخطوة 78 (assert_prefs_same)
- **81 logcat_mark**: محجوبة بسبب: بوّابة فاشلة: الخطوة 78 (assert_prefs_same)
