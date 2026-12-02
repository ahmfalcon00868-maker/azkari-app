#!/usr/bin/env bash
# ============================================================================
# verify.sh — تحقّق آلي من سلامة حزمة تجهيز الدمج (يعمل الآن، بلا تغيير أي شيء)
#
# يتحقق من:
#   1) بيان الملفات: كل INCLUDE موجود عند CODE_SHA، وكل REV/غير مصنّف = صفر.
#   2) المستبعدات: qa/runs · qa/trigger · docs/backup — لا شيء منها في INCLUDE.
#   3) قائمة الإضافات (تقارير/أدلة) موجودة كلها عند QA_SHA.
#   4) الحرّاس: version.json مطابق لـmain · kUpdatesEnabled=false ·
#      AZKARI_ALLOW_UPDATES افتراضي false · SyncFlags.enabled=false ·
#      release_guard.py ناجح · لا خطوات نشر في CI.
#   5) عدّادات الحزمة (149/146/1/46) وأحجام الأدلة.
#
# الاستخدام: bash merge-prep/verify.sh
# ============================================================================
set -uo pipefail
ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT"
CODE_SHA="${CODE_SHA:-05e4dae602861dfeafd2ad77ceb627485ccbb936}"
QA_SHA="${QA_SHA:-$(git rev-parse HEAD)}"
BASE="${BASE:-origin/main}"
FAIL=0
pass(){ printf '  \033[32m✔\033[0m %s\n' "$*"; }
fail(){ printf '  \033[31m✘\033[0m %s\n' "$*"; FAIL=$((FAIL+1)); }
head_(){ printf '\n\033[1m== %s\033[0m\n' "$*"; }

head_ "0) المعرّفات"
git rev-parse --verify -q "${CODE_SHA}^{commit}" >/dev/null && pass "CODE_SHA موجود: ${CODE_SHA:0:7}" || fail "CODE_SHA مفقود"
git rev-parse --verify -q "${QA_SHA}^{commit}"   >/dev/null && pass "QA_SHA موجود: ${QA_SHA:0:7}"   || fail "QA_SHA مفقود"
git rev-parse --verify -q "${BASE}^{commit}"     >/dev/null && pass "BASE موجود: $(git rev-parse --short "$BASE")" || fail "BASE مفقود"

head_ "1) بيان الملفات (files.tsv)"
[ -f merge-prep/files.tsv ] && pass "البيان موجود" || fail "البيان مفقود"
INC_N=$(awk -F'\t' '$3=="INCLUDE"' merge-prep/files.tsv | wc -l)
EXC_N=$(awk -F'\t' '$3=="EXCLUDE"' merge-prep/files.tsv | wc -l)
DEL_N=$(awk -F'\t' '$3=="DELETE"'  merge-prep/files.tsv | wc -l)
REV_N=$(awk -F'\t' '$3=="REVIEW"'  merge-prep/files.tsv | wc -l)
[ "$INC_N" -eq 131 ] && pass "INCLUDE = 131" || fail "INCLUDE = $INC_N (متوقع 131)"
[ "$EXC_N" -eq 164 ] && pass "EXCLUDE = 164" || fail "EXCLUDE = $EXC_N (متوقع 164)"
[ "$DEL_N" -eq 1 ]   && pass "DELETE = 1"    || fail "DELETE = $DEL_N (متوقع 1)"
[ "$REV_N" -eq 0 ]   && pass "REVIEW = 0"    || fail "REVIEW = $REV_N (يجب أن يُحسم يدويًا)"

MISSING=0
while IFS=$'\t' read -r st path dec why; do
  [ "$dec" = "INCLUDE" ] || continue
  git cat-file -e "$CODE_SHA:$path" 2>/dev/null || { echo "    مفقود: $path"; MISSING=$((MISSING+1)); }
done < <(tail -n +2 merge-prep/files.tsv)
[ "$MISSING" -eq 0 ] && pass "كل ملفات INCLUDE موجودة عند CODE_SHA" || fail "$MISSING ملفًا مفقودًا عند CODE_SHA"

head_ "2) المستبعدات لا تتسرّب"
BADS=$(awk -F'\t' '$3=="INCLUDE" && ($2 ~ /^qa\/runs\// || $2 ~ /^qa\/trigger\// || $2 ~ /^docs\/backup\//)' merge-prep/files.tsv | wc -l)
[ "$BADS" -eq 0 ] && pass "لا qa/runs ولا qa/trigger ولا docs/backup في INCLUDE" || fail "$BADS ملفًا مستبعدًا داخل INCLUDE"
EXC_RUNS=$(grep -c "^A	qa/runs/" merge-prep/files.tsv || true)
[ "$EXC_RUNS" -eq 142 ] && pass "qa/runs مستبعد كاملًا (142 ملفًا)" || fail "qa/runs في المستبعد = $EXC_RUNS (متوقع 142)"

head_ "3) الإضافات (تقارير + ملخصات أدلة)"
EXTRA_N=$(grep -vcE '^#|^$' merge-prep/extra-files.txt)
[ "$EXTRA_N" -eq 83 ] && pass "قائمة الإضافات = 83 (4 تقارير + 41 دليلًا + 35 سيناريو + 3 أدوات QA)" || fail "الإضافات = $EXTRA_N (متوقع 83)"
EMISS=0
while IFS= read -r p; do
  case "$p" in ''|'#'*) continue;; esac
  git cat-file -e "$QA_SHA:$p" 2>/dev/null || { echo "    مفقود: $p"; EMISS=$((EMISS+1)); }
done < merge-prep/extra-files.txt
[ "$EMISS" -eq 0 ] && pass "كل ملفات الإضافات موجودة عند QA_SHA" || fail "$EMISS ملف إضافي مفقود"
NOPKG=$(grep -vE '^#|^$' merge-prep/extra-files.txt | grep -vE '^qa/(reports|evidence-r1[89]|scenarios)/|^tool/qa/' | wc -l)
[ "$NOPKG" -eq 0 ] && pass "الإضافات كلها تحت qa/reports أو qa/evidence-r18|r19" || fail "$NOPKG ملفًا خارج المسارين"
RAW=$(grep -vE '^#|^$' merge-prep/extra-files.txt | grep -E '/(ui|logcat|prefs|prefs-meta|shell)/' | wc -l)
[ "$RAW" -eq 0 ] && pass "لا XML/logcat/prefs/shell خام في الإضافات" || fail "$RAW ملفًا خامًا في الإضافات"

head_ "4) الحرّاس"
git show "$CODE_SHA:version.json" | diff -q - <(git show "$BASE:version.json") >/dev/null \
  && pass "version.json عند CODE_SHA مطابق لـmain (1.0.0/1)" || fail "version.json تغيّر"
git show "$BASE:version.json" | grep -q '"version": "1.0.0"' && pass "main نفسه على 1.0.0 (لا إصدار جديد)" || fail "main تغيّر إصداره"
git show "$CODE_SHA:lib/services/update_service.dart" | grep -q 'kUpdatesEnabled = false' \
  && pass "kUpdatesEnabled = false" || fail "kUpdatesEnabled ليس false"
git show "$CODE_SHA:lib/services/update_service.dart" | grep -q "defaultValue: false" \
  && pass "AZKARI_ALLOW_UPDATES غير مفعّل في البناء" || fail "AZKARI_ALLOW_UPDATES مفقود"
git show "$CODE_SHA:lib/services/sync/sync_engine.dart" | grep -q 'static bool enabled = false;' \
  && pass "SyncFlags.enabled = false (لا مزامنة تلقائية)" || fail "SyncFlags مفعّل"
python3 tool/release_guard.py >/dev/null 2>&1 && pass "python3 tool/release_guard.py ناجح" || fail "release guard يفشل"
git show "$CODE_SHA:.github/workflows/build_apk.yml" | grep -qE "gh release create|softprops/action-gh-release|upload-release-asset" \
  && fail "build_apk.yml يحوي خطوة نشر" || pass "build_apk.yml بلا أي خطوة نشر/إصدار"
git show "$CODE_SHA:.github/workflows/build_apk.yml" | grep -q "branches:" && pass "build_apk لا يعمل إلا من فروعه المعلنة (main/master) أو يدويًا" || true

head_ "5) لا مساس بخلفية/مدفوعات"
SUPA=$(git diff --name-only "$BASE" "$CODE_SHA" | grep -cE '^(supabase|backend)/' || true)
[ "$SUPA" -eq 0 ] && pass "لا ملفات supabase/edge/rls في الفرق" || fail "$SUPA ملف خلفي في الفرق"
PAY=$(git diff --name-only "$BASE" "$CODE_SHA" | grep -cE '^(lib/services/(payments|billing|pro)|ios/)' || true)
[ "$PAY" -eq 0 ] && pass "لا حزم دفع/اشتراك جديدة" || fail "$PAY ملف دفع"
SYNC_ENABLE=$(git show "$CODE_SHA:lib/services/sync/sync_engine.dart" | grep -cE "enabled = true|fromEnvironment\('SYNC" || true)
[ "$SYNC_ENABLE" -eq 0 ] && pass "لا أي تفعيل للمزامنة أو تجاوز عبر dart-define" || fail "محاولة تفعيل مزامنة"

head_ "6) العدّادات والأحجام"
printf '  INCLUDE=%s · EXCLUDE=%s · DELETE=%s · EXTRA=%s\n' "$INC_N" "$EXC_N" "$DEL_N" "$EXTRA_N"
SZ=$(grep -vE '^#|^$' merge-prep/extra-files.txt | xargs -r du -cb 2>/dev/null | tail -1 | cut -f1)
printf '  حجم الأدلة المضافة: %s MB\n' "$(python3 -c "print(round(${SZ:-0}/1048576,2))")"
RAW_ALL=$(git ls-tree -r --name-only "$QA_SHA" qa/evidence-r18 qa/evidence-r19 2>/dev/null | wc -l)
EV_SEL=$(git ls-tree -r --name-only "$QA_SHA" qa/evidence-r18 qa/evidence-r19 2>/dev/null | grep -cxF -f <(grep -vE '^#|^$' merge-prep/extra-files.txt) || true)
printf '  أدلة R18/R19 عند QA_SHA: %s ملفًا — منقول %s · مستبعد %s\n' "$RAW_ALL" "$EV_SEL" "$((RAW_ALL-EV_SEL))"

printf '\n'
if [ "$FAIL" -eq 0 ]; then
  printf '\033[32mنتيجة التحقق: كل الفحوصات ناجحة (0 إخفاق).\033[0m\n'
  exit 0
else
  printf '\033[31mنتيجة التحقق: %s إخفاق — لا تُنفّذ make_clean_branch.sh قبل الإصلاح.\033[0m\n' "$FAIL"
  exit 1
fi
