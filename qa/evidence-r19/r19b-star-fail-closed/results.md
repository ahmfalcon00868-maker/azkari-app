# QA run

run_id: 46783060677
request: manual
scenario: r19b-f11-star-fail-closed
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 87 · pass 87 · fail 0 · blocked 0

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
| 15 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 16 | shell | **PASS** | [id] rc=0 uid=0(root) gid=0(root) groups=0(root),1004(input),1007(log),1011(adb),1015(sdcard_rw),1028(sdcard_r),1078(ext_data_rw),1079(ext_obb_rw),3001(net_bt_a |  |
| 17 | assert_shell_contains | **PASS** | 'uid=0' ظاهر ✓ في 'id' |  |
| 18 | shell | **PASS** | [appuid] rc=0 USER           PID ARGS                        |  |
| 19 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 20 | sleep | **PASS** | slept 2500ms |  |
| 21 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 22 | sleep | **PASS** | slept 800ms |  |
| 23 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 24 | sleep | **PASS** | slept 400ms |  |
| 25 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 26 | sleep | **PASS** | slept 400ms |  |
| 27 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 28 | sleep | **PASS** | slept 2500ms |  |
| 29 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 30 | sleep | **PASS** | slept 1000ms |  |
| 31 | dump | **PASS** | ui/b1_reader_before.xml (28 nodes) |  |
| 32 | shot | **PASS** | shots/b1_reader_before.png |  |
| 33 | assert_text | **PASS** | assert_text 'إزالة من المفضلة' ✓ |  |
| 34 | prefs_snapshot | **PASS** | snapshot before: sha=f0ebb482c14a favorites=9 items=85 counts_sum=0 stat=(660) |  |
| 35 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 36 | logcat_mark | **PASS** | logcat/before_fail_star.txt |  |
| 37 | shell | **PASS** | [mode0] rc=0 771 |  |
| 38 | shell | **PASS** | [inject] rc=0 dr-xr-xr-x 2 u0_a192 u0_a192 4096 2026-12-02 00:59 /data/data/com.flc.azkari/shared_prefs |  |
| 39 | assert_shell_contains | **PASS** | 'dr-xr-xr-x' ظاهر ✓ في 'inject' |  |
| 40 | shell | **PASS** | [inject_stat] rc=0 555 u0_a192 u0_a192 /data/data/com.flc.azkari/shared_prefs |  |
| 41 | dump | **PASS** | ui/xx_after_injection.xml (28 nodes) |  |
| 42 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (102,342) |  |
| 43 | sleep | **PASS** | slept 500ms |  |
| 44 | assert_text | **PASS** | assert_text 'تعذّر حفظ التغيير' ✓ |  |
| 45 | dump | **PASS** | ui/b2_after_fail_star.xml (28 nodes) |  |
| 46 | shot | **PASS** | shots/b2_after_fail_star.png |  |
| 47 | assert_prefs_same | **PASS** | المحفوظ لم يتغيّر ✓ [before→before_same] favorites=9->9, items=85->85, counts_sum=0->0, sha f0ebb482c1->f0ebb482c1 |  |
| 48 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 49 | logcat_mark | **PASS** | logcat/after_fail_star.txt |  |
| 50 | shell | **PASS** | [restore] rc=0 drwxrwx--x 2 u0_a192 u0_a192 4096 2026-12-02 00:59 /data/data/com.flc.azkari/shared_prefs |  |
| 51 | assert_shell_contains | **PASS** | 'drwx' ظاهر ✓ في 'restore' |  |
| 52 | sleep | **PASS** | slept 1500ms |  |
| 53 | prefs_snapshot | **PASS** | snapshot post_restore: sha=f0ebb482c14a favorites=9 items=85 counts_sum=0 stat=(660) |  |
| 54 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 55 | logcat_mark | **PASS** | logcat/before_control_star.txt |  |
| 56 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (102,342) |  |
| 57 | sleep | **PASS** | slept 1500ms |  |
| 58 | dump | **PASS** | ui/b3_after_control_star.xml (28 nodes) |  |
| 59 | shot | **PASS** | shots/b3_after_control_star.png |  |
| 60 | assert_prefs_differs | **PASS** | المحفوظ تغيّر ✓ [post_restore→post_restore_diff] favorites=9->8, items=85->85, counts_sum=0->0, sha f0ebb482c1->b9c38fd91e |  |
| 61 | prefs_snapshot | **PASS** | snapshot after_control: sha=b9c38fd91e5d favorites=8 items=85 counts_sum=0 stat=(660) |  |
| 62 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 63 | logcat_mark | **PASS** | logcat/after_control_star.txt |  |
| 64 | force_stop | **PASS** | stopped com.flc.azkari |  |
| 65 | sleep | **PASS** | slept 1500ms |  |
| 66 | launch | **PASS** | launched com.flc.azkari/com.ryanheise.audioservice.AudioServiceActivity (Starting: Intent { cmp=com.flc.azkari/com.ryanheise.audioservice.AudioServiceAct) |  |
| 67 | sleep | **PASS** | slept 9000ms |  |
| 68 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 69 | sleep | **PASS** | slept 1500ms |  |
| 70 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 71 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 72 | sleep | **PASS** | slept 2500ms |  |
| 73 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 74 | sleep | **PASS** | slept 800ms |  |
| 75 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 76 | sleep | **PASS** | slept 400ms |  |
| 77 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 78 | sleep | **PASS** | slept 2500ms |  |
| 79 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 80 | sleep | **PASS** | slept 1000ms |  |
| 81 | dump | **PASS** | ui/b4_reader_after_restart.xml (28 nodes) |  |
| 82 | shot | **PASS** | shots/b4_reader_after_restart.png |  |
| 83 | prefs_snapshot | **PASS** | snapshot after_restart: sha=b9c38fd91e5d favorites=8 items=85 counts_sum=0 stat=(660) |  |
| 84 | assert_prefs_same | **PASS** | المحفوظ لم يتغيّر ✓ [after_control→after_control_same] favorites=8->8, items=85->85, counts_sum=0->0, sha b9c38fd91e->b9c38fd91e |  |
| 85 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(3 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 86 | assert_no_crash | **PASS** | no crash ✓ |  |
| 87 | logcat_mark | **PASS** | logcat/final.txt |  |
