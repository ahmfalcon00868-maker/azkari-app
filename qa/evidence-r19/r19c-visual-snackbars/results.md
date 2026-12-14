# QA run

run_id: 46783810945
request: manual
scenario: r19c-snackbar-visual
api: 34
source build_apk run: 46714794768
apk sha256: 66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416

**result: FAIL** — steps 66 · pass 65 · fail 1 · blocked 0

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
| 17 | tap_tab | **PASS** | tap 'المزيد' @ (105,1460) |  |
| 18 | sleep | **PASS** | slept 2500ms |  |
| 19 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 20 | sleep | **PASS** | slept 800ms |  |
| 21 | tap_text | **PASS** | tap 'المفضلة' @ (360,1052) |  |
| 22 | sleep | **PASS** | slept 2500ms |  |
| 23 | dismiss_tips | **PASS** | no tips |  |
| 24 | sleep | **PASS** | slept 800ms |  |
| 25 | prefs_snapshot | **PASS** | snapshot before_a: sha=f0ebb482c14a favorites=9 items=85 counts_sum=0 stat=(660) |  |
| 26 | shell | **PASS** | [mode0] rc=0 771 |  |
| 27 | shell | **PASS** | [inject] rc=0 dr-xr-xr-x 2 u0_a192 u0_a192 4096 2026-12-02 01:04 /data/data/com.flc.azkari/shared_prefs |  |
| 28 | assert_shell_contains | **PASS** | 'dr-xr-xr-x' ظاهر ✓ في 'inject' |  |
| 29 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (106,258) |  |
| 30 | sleep | **PASS** | slept 250ms |  |
| 31 | shot | **PASS** | shots/c1_snackbar_favorites.png |  |
| 32 | dump | **PASS** | ui/c2_snackbar_favorites.xml (21 nodes) |  |
| 33 | assert_text | **PASS** | assert_text 'بقيت الذكر مفضلة' ✓ |  |
| 34 | assert_prefs_same | **PASS** | المحفوظ لم يتغيّر ✓ [before_a→before_a_same] favorites=9->9, items=85->85, counts_sum=0->0, sha f0ebb482c1->f0ebb482c1 |  |
| 35 | shell | **PASS** | [restore] rc=0 drwxrwx--x 2 u0_a192 u0_a192 4096 2026-12-02 01:04 /data/data/com.flc.azkari/shared_prefs |  |
| 36 | assert_shell_contains | **PASS** | 'drwx' ظاهر ✓ في 'restore' |  |
| 37 | sleep | **PASS** | slept 1000ms |  |
| 38 | back | **PASS** | back |  |
| 39 | sleep | **PASS** | slept 1500ms |  |
| 40 | tap_tab | **PASS** | tap 'الأذكار' @ (360,1460) |  |
| 41 | sleep | **PASS** | slept 2500ms |  |
| 42 | dismiss_tips | **PASS** | dismissed 1 tip(s) |  |
| 43 | sleep | **PASS** | slept 800ms |  |
| 44 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 45 | sleep | **PASS** | slept 400ms |  |
| 46 | scroll_up | **PASS** | scroll_up (1080x2400) |  |
| 47 | sleep | **PASS** | slept 400ms |  |
| 48 | tap_text | **PASS** | tap 'أذكار الصباح' @ (529,306) |  |
| 49 | sleep | **PASS** | slept 2500ms |  |
| 50 | dismiss_tips | **PASS** | dismissed 4 tip(s) |  |
| 51 | sleep | **PASS** | slept 1000ms |  |
| 52 | prefs_snapshot | **PASS** | snapshot before_b: sha=f0ebb482c14a favorites=9 items=85 counts_sum=0 stat=(660) |  |
| 53 | shell | **PASS** | [mode0] rc=0 771 |  |
| 54 | shell | **PASS** | [inject] rc=0 dr-xr-xr-x 2 u0_a192 u0_a192 4096 2026-12-02 01:04 /data/data/com.flc.azkari/shared_prefs |  |
| 55 | assert_shell_contains | **PASS** | 'dr-xr-xr-x' ظاهر ✓ في 'inject' |  |
| 56 | tap_desc | **PASS** | tap 'إزالة من المفضلة' @ (102,342) |  |
| 57 | sleep | **PASS** | slept 250ms |  |
| 58 | shot | **PASS** | shots/c3_snackbar_reader.png |  |
| 59 | dump | **PASS** | ui/c4_snackbar_reader.xml (29 nodes) |  |
| 60 | assert_text | **FAIL** | AssertionError: 'تعذّر حفظ التغيير' غير موجود على الشاشة | logcat/fail_60_assert_text.txt, shots/60_assert_text_FAIL.png |
| 61 | assert_prefs_same | **PASS** | المحفوظ لم يتغيّر ✓ [before_b→before_b_same] favorites=9->9, items=85->85, counts_sum=0->0, sha f0ebb482c1->f0ebb482c1 |  |
| 62 | shell | **PASS** | [restore] rc=0 drwxrwx--x 2 u0_a192 u0_a192 4096 2026-12-02 01:04 /data/data/com.flc.azkari/shared_prefs |  |
| 63 | assert_shell_contains | **PASS** | 'drwx' ظاهر ✓ في 'restore' |  |
| 64 | sleep | **PASS** | slept 1000ms |  |
| 65 | assert_no_crash | **PASS** | no crash ✓ |  |
| 66 | logcat_mark | **PASS** | logcat/final.txt |  |

## FAIL
- **60 assert_text**: AssertionError: 'تعذّر حفظ التغيير' غير موجود على الشاشة
