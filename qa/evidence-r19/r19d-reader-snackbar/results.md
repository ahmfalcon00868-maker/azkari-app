# QA run

run_id: 46784434768
request: manual
scenario: r19d-reader-snackbar-clean
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: PASS** — steps 47 · pass 47 · fail 0 · blocked 0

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
| 10 | tap_text | **PASS** | tap 'تم' @ (500,1096) |  |
| 11 | sleep | **PASS** | slept 4000ms |  |
| 12 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 13 | sleep | **PASS** | slept 1500ms |  |
| 14 | assert_screen | **PASS** | marker=المهام اليومية (38 nodes, sig=70550940ed1fe70d) |  |
| 15 | shell | **PASS** | [id] rc=0 uid=0(root) gid=0(root) groups=0(root),1004(input),1007(log),1011(adb),1015(sdcard_rw),1028(sdcard_r),1078(ext_data_rw),1079(ext_obb_rw),3001(net_bt_a |  |
| 16 | assert_shell_contains | **PASS** | 'uid=0' ظاهر ✓ في 'id' |  |
| 17 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 18 | sleep | **PASS** | slept 2500ms |  |
| 19 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 20 | sleep | **PASS** | slept 800ms |  |
| 21 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 22 | sleep | **PASS** | slept 400ms |  |
| 23 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 24 | sleep | **PASS** | slept 400ms |  |
| 25 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 26 | sleep | **PASS** | slept 2500ms |  |
| 27 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 28 | sleep | **PASS** | slept 1000ms |  |
| 29 | dump | **PASS** | ui/d1_reader_before.xml (28 nodes) |  |
| 30 | shot | **PASS** | shots/d1_reader_before.png |  |
| 31 | prefs_snapshot | **PASS** | snapshot before: sha=f0ebb482c14a favorites=9 items=85 counts_sum=0 stat=(660) |  |
| 32 | shell | **PASS** | [mode0] rc=0 771 |  |
| 33 | shell | **PASS** | [inject] rc=0 dr-xr-xr-x 2 u0_a192 u0_a192 4096 2026-12-02 01:08 /data/data/com.flc.azkari/shared_prefs |  |
| 34 | assert_shell_contains | **PASS** | 'dr-xr-xr-x' ظاهر ✓ في 'inject' |  |
| 35 | logcat_mark | **PASS** | logcat/before_fail_star.txt |  |
| 36 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (102,342) |  |
| 37 | sleep | **PASS** | slept 300ms |  |
| 38 | assert_text | **PASS** | assert_text 'تعذّر حفظ التغيير' ✓ |  |
| 39 | shot | **PASS** | shots/d2_snackbar_reader.png |  |
| 40 | dump | **PASS** | ui/d2_snackbar_reader.xml (28 nodes) |  |
| 41 | logcat_mark | **PASS** | logcat/after_fail_star.txt |  |
| 42 | assert_prefs_same | **PASS** | المحفوظ لم يتغيّر ✓ [before→before_same] favorites=9->9, items=85->85, counts_sum=0->0, sha f0ebb482c1->f0ebb482c1 |  |
| 43 | dump_prefs | **PASS** | prefs: FlutterSecureKeyStorage.xml(1 keys), FlutterSecureStorage.xml(2 keys), FlutterSecureStorageConfiguration:FlutterSecureStorage.xml(2 keys), FlutterSharedP |  |
| 44 | shell | **PASS** | [restore] rc=0 drwxrwx--x 2 u0_a192 u0_a192 4096 2026-12-02 01:08 /data/data/com.flc.azkari/shared_prefs |  |
| 45 | assert_shell_contains | **PASS** | 'drwx' ظاهر ✓ في 'restore' |  |
| 46 | assert_no_crash | **PASS** | no crash ✓ |  |
| 47 | logcat_mark | **PASS** | logcat/final.txt |  |
