#!/usr/bin/env bash
# ============================================================================
# verify.sh — تحقّق آلي من سلامة حزمة تجهيز الدمج (قراءة فقط، لا يغيّر شيئًا)
#
# يتحقق من:
#   0) المعرّفات: CODE_SHA · QA_SHA (مُثبَّت صراحةً) · BASE.
#   1) بيان الملفات: 130 INCLUDE · 165 EXCLUDE · 1 DELETE · 0 REVIEW،
#      وكل INCLUDE موجود عند CODE_SHA.
#   2) المستبعدات: qa/runs · qa/scenarios · tool/qa · qa/trigger · docs/backup
#      — لا شيء منها في INCLUDE.
#   3) الإضافات: 45 ملفًا (4 تقارير + 41 دليلًا) موجودة كلها عند QA_SHA،
#      وكلها تحت qa/reports أو qa/evidence-r18|r19، وبلا XML/logcat/prefs/shell.
#   4) الحرّاس: version.json · kUpdatesEnabled · AZKARI_ALLOW_UPDATES ·
#      SyncFlags · Release Guard · لا نشر في CI.
#   5) لا مساس بخلفية/مدفوعات/مزامنة.
#   6) العدّادات والأحجام.
#
# الاستخدام:
#   QA_SHA=6c42ce7d4b34fcb7077ad995087a6491423a7b0d bash merge-prep/verify.sh
# ============================================================================
set -uo pipefail
ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT"
CODE_SHA="${CODE_SHA:-05e4dae602861dfeafd2ad77ceb627485ccbb936}"
QA_SHA="${QA_SHA:-6c42ce7d4b34fcb7077ad995087a6491423a7b0d}"   # مُثبَّت — لا يعتمد على HEAD
BASE="${BASE:-origin/main}"
FAIL=0
pass(){ printf '  \033[32m✔\033[0m %s\n' "$*"; }
fail(){ printf '  \033[31m✘\033[0m %s\n' "$*"; FAIL=$((FAIL+1)); }
head_(){ printf '\n\033[1m== %s\033[0m\n' "$*"; }

PIN_CODE="05e4dae602861dfeafd2ad77ceb627485ccbb936"
PIN_QA="6c42ce7d4b34fcb7077ad995087a6491423a7b0d"
PIN_BASE="origin/main"

head_ "0) المعرّفات"
if [ "${ALLOW_UNPINNED_SHA:-0}" = "1" ]; then
  fail "V5: تشغيل مُتجاوَز للمعرّفات (ALLOW_UNPINNED_SHA=1) — النتيجة لا تصادق على الحزمة المثبَّتة"
else
  [ "$CODE_SHA" = "$PIN_CODE" ] && pass "CODE_SHA مثبَّت حرفيًا (${PIN_CODE:0:7})" || fail "CODE_SHA مُتجاوَز: $CODE_SHA"
  [ "$QA_SHA"   = "$PIN_QA"   ] && pass "QA_SHA مثبَّت حرفيًا (${PIN_QA:0:7})"   || fail "QA_SHA مُتجاوَز: $QA_SHA"
  [ "$BASE"     = "$PIN_BASE" ] && pass "BASE مثبَّت حرفيًا ($PIN_BASE)"        || fail "BASE مُتجاوَز: $BASE"
fi
git rev-parse --verify -q "${CODE_SHA}^{commit}" >/dev/null && pass "CODE_SHA موجود: ${CODE_SHA:0:7}" || fail "CODE_SHA مفقود"
git rev-parse --verify -q "${QA_SHA}^{commit}"   >/dev/null && pass "QA_SHA مثبَّت وموجود: ${QA_SHA:0:7}" || fail "QA_SHA مفقود: $QA_SHA"
git rev-parse --verify -q "${BASE}^{commit}"     >/dev/null && pass "BASE موجود: $(git rev-parse --short "$BASE")" || fail "BASE مفقود"
git cat-file -e "$QA_SHA:qa/reports/final-closure-r14-r19.md" 2>/dev/null \
  && pass "QA_SHA يحمل الأدلة المطلوبة (تقرير الإغلاق)" || fail "QA_SHA لا يحمل الأدلة المطلوبة"

head_ "1) بيان الملفات (files.tsv)"
[ -f merge-prep/files.tsv ] && pass "البيان موجود" || fail "البيان مفقود"
INC_N=$(awk -F'\t' '$3=="INCLUDE"' merge-prep/files.tsv | wc -l)
EXC_N=$(awk -F'\t' '$3=="EXCLUDE"' merge-prep/files.tsv | wc -l)
DEL_N=$(awk -F'\t' '$3=="DELETE"'  merge-prep/files.tsv | wc -l)
REV_N=$(awk -F'\t' '$3=="REVIEW"'  merge-prep/files.tsv | wc -l)
[ "$INC_N" -eq 130 ] && pass "INCLUDE = 130" || fail "INCLUDE = $INC_N (متوقع 130)"
[ "$EXC_N" -eq 165 ] && pass "EXCLUDE = 165" || fail "EXCLUDE = $EXC_N (متوقع 165)"
[ "$DEL_N" -eq 1 ]   && pass "DELETE = 1"    || fail "DELETE = $DEL_N (متوقع 1)"
[ "$REV_N" -eq 0 ]   && pass "REVIEW = 0"    || fail "REVIEW = $REV_N (يجب أن يُحسم يدويًا)"

# --- L1) رفض التكرار: مسار مكرر أو صف مكرر ---
DUP_P=$(tail -n +2 merge-prep/files.tsv | cut -f2 | sed '/^$/d' | sort | uniq -d)
[ -z "$DUP_P" ] && pass "لا مسارات مكرّرة في البيان" || fail "مسارات مكرّرة: $(printf '%s ' $DUP_P)"
DUP_R=$(tail -n +2 merge-prep/files.tsv | sed '/^$/d' | sort | uniq -d)
[ -z "$DUP_R" ] && pass "لا صفوف مكرّرة حرفيًا" || fail "صفوف مكرّرة: $(printf '%s ' "$DUP_R" | cut -c1-120)"
OVL=$(comm -12 <(awk -F'\t' '$3=="INCLUDE"{print $2}' merge-prep/files.tsv | sort -u) <(grep -vE '^#|^$' merge-prep/extra-files.txt | sort -u))
[ -z "$OVL" ] && pass "لا تداخل بين INCLUDE والإضافات" || fail "تداخل: $(printf '%s ' $OVL)"

# --- V1) اكتمال البيان: يجب أن يغطي فرق git بالضبط، بلا نقص ولا زيادة ---
DIFF_SET="$(mktemp)"; TSV_SET="$(mktemp)"
git diff --name-only "$BASE" "$CODE_SHA" | sort -u > "$DIFF_SET"
tail -n +2 merge-prep/files.tsv | cut -f2 | sort -u > "$TSV_SET"
DIFF_N=$(wc -l < "$DIFF_SET"); TSV_N=$(wc -l < "$TSV_SET")
TSV_MISS=$(comm -23 "$DIFF_SET" "$TSV_SET" | wc -l)
TSV_EXTRA=$(comm -13 "$DIFF_SET" "$TSV_SET" | wc -l)
if [ "$TSV_MISS" -eq 0 ] && [ "$TSV_EXTRA" -eq 0 ]; then
  pass "البيان يغطي فرق git بالضبط ($DIFF_N ملفًا · لا ناقص ولا زائد)"
else
  comm -23 "$DIFF_SET" "$TSV_SET" | sed -n '1,10p' | sed 's/^/    غير مُدرَج: /'
  comm -13 "$DIFF_SET" "$TSV_SET" | sed -n '1,10p' | sed 's/^/    ليس في الفرق: /'
  fail "البيان لا يطابق الفرق (ناقص $TSV_MISS · زائد $TSV_EXTRA · فرق $DIFF_N · بيان $TSV_N)"
fi
rm -f "$DIFF_SET" "$TSV_SET"

MISSING=0
while IFS=$'\t' read -r st path dec why; do
  [ "$dec" = "INCLUDE" ] || continue
  git cat-file -e "$CODE_SHA:$path" 2>/dev/null || { echo "    مفقود: $path"; MISSING=$((MISSING+1)); }
done < <(tail -n +2 merge-prep/files.tsv)
[ "$MISSING" -eq 0 ] && pass "كل ملفات INCLUDE موجودة عند CODE_SHA" || fail "$MISSING ملفًا مفقودًا عند CODE_SHA"

head_ "2) المستبعدات لا تتسرّب"
BADS=$(awk -F'\t' '$3=="INCLUDE" && ($2 ~ /^qa\/runs\// || $2 ~ /^qa\/trigger\// || $2 ~ /^qa\/scenarios\// || $2 ~ /^tool\/qa\// || $2 ~ /^docs\/backup\//)' merge-prep/files.tsv | wc -l)
[ "$BADS" -eq 0 ] && pass "لا qa/runs ولا qa/scenarios ولا tool/qa ولا qa/trigger ولا docs/backup في INCLUDE" || fail "$BADS ملفًا مستبعدًا داخل INCLUDE"
EXC_RUNS=$(grep -c "^A	qa/runs/" merge-prep/files.tsv || true)
[ "$EXC_RUNS" -eq 142 ] && pass "qa/runs مستبعد كاملًا (142 ملفًا)" || fail "qa/runs في المستبعد = $EXC_RUNS (متوقع 142)"
WF=$(awk -F'\t' '$2==".github/workflows/qa_scenario.yml"{print $3}' merge-prep/files.tsv)
[ "$WF" = "EXCLUDE" ] && pass "qa_scenario.yml مستبعد (يعتمد على tool/qa وqa/trigger غير المنقولين)" || fail "qa_scenario.yml ليس EXCLUDE"

head_ "3) الإضافات (تقارير + ملخصات أدلة)"
EXTRA_N=$(grep -vcE '^#|^$' merge-prep/extra-files.txt)
[ "$EXTRA_N" -eq 45 ] && pass "قائمة الإضافات = 45 (4 تقارير + 41 دليلًا)" || fail "الإضافات = $EXTRA_N (متوقع 45)"
EMISS=0
while IFS= read -r p; do
  case "$p" in ''|'#'*) continue;; esac
  git cat-file -e "$QA_SHA:$p" 2>/dev/null || { echo "    مفقود: $p"; EMISS=$((EMISS+1)); }
done < merge-prep/extra-files.txt
[ "$EMISS" -eq 0 ] && pass "كل ملفات الإضافات موجودة عند QA_SHA" || fail "$EMISS ملف إضافي مفقود"
NOPKG=$(grep -vE '^#|^$' merge-prep/extra-files.txt | grep -vE '^qa/(reports|evidence-r1[89])/' | wc -l)
[ "$NOPKG" -eq 0 ] && pass "الإضافات كلها تحت qa/reports أو qa/evidence-r18|r19" || fail "$NOPKG ملفًا خارج المسارين"
RAW=$(grep -vE '^#|^$' merge-prep/extra-files.txt | grep -E '/(ui|logcat|prefs|prefs-meta|shell)/' | wc -l)
[ "$RAW" -eq 0 ] && pass "لا XML/logcat/prefs/shell خام في الإضافات" || fail "$RAW ملفًا خامًا في الإضافات"
SCEN=$(grep -vE '^#|^$' merge-prep/extra-files.txt | grep -cE '^(qa/scenarios/|tool/qa/)' || true)
[ "$SCEN" -eq 0 ] && pass "لا qa/scenarios ولا tool/qa في الإضافات" || fail "$SCEN ملفًا من خارج النطاق"
EV=$(grep -vE '^#|^$' merge-prep/extra-files.txt | grep -c '^qa/evidence-' || true)
[ "$EV" -eq 41 ] && pass "ملفات الأدلة = 41 (10 حزم)" || fail "ملفات الأدلة = $EV (متوقع 41)"
RPT=$(grep -vE '^#|^$' merge-prep/extra-files.txt | grep -c '^qa/reports/' || true)
[ "$RPT" -eq 4 ] && pass "تقارير من رأس الفرع = 4 (r17 · r18 · r19 · الإغلاق)" || fail "تقارير = $RPT (متوقع 4)"

head_ "4) الحرّاس"
git show "$CODE_SHA:version.json" | diff -q - <(git show "$BASE:version.json") >/dev/null \
  && pass "version.json عند CODE_SHA مطابق لـmain (1.0.0/1)" || fail "version.json تغيّر"
git show "$BASE:version.json" | grep -q '"version": "1.0.0"' && pass "main نفسه على 1.0.0 (لا إصدار جديد)" || fail "main تغيّر إصداره"
git show "$CODE_SHA:lib/services/update_service.dart" | grep -q 'kUpdatesEnabled = false' \
  && pass "kUpdatesEnabled = false" || fail "kUpdatesEnabled ليس false"
git show "$CODE_SHA:lib/services/update_service.dart" | grep -q "bool.fromEnvironment('AZKARI_ALLOW_UPDATES', defaultValue: false)" \
  && pass "AZKARI_ALLOW_UPDATES غير مفعّل في البناء" || fail "AZKARI_ALLOW_UPDATES مفقود/مفعّل"
git show "$CODE_SHA:lib/services/sync/sync_engine.dart" | grep -q 'static bool enabled = false;' \
  && pass "SyncFlags.enabled = false (لا مزامنة تلقائية)" || fail "SyncFlags مفعّل"
# --- F6) تشغيل Release Guard على محتوى CODE_SHA لا على شجرة العمل (شجرة main النظيفة لا تحوي tool/) ---
GR_ROOT="$(mktemp -d)"
GR_OK=1
mkdir -p "$GR_ROOT/tool" "$GR_ROOT/lib/services" "$GR_ROOT/.github/workflows"
git show "$CODE_SHA:tool/release_guard.py" > "$GR_ROOT/tool/release_guard.py" 2>/dev/null || GR_OK=0
git show "$CODE_SHA:lib/services/update_service.dart" > "$GR_ROOT/lib/services/update_service.dart" 2>/dev/null || GR_OK=0
git show "$CODE_SHA:pubspec.yaml" > "$GR_ROOT/pubspec.yaml" 2>/dev/null || GR_OK=0
git show "$CODE_SHA:version.json" > "$GR_ROOT/version.json" 2>/dev/null || GR_OK=0
for wf in $(git ls-tree -r --name-only "$CODE_SHA" -- .github/workflows/ 2>/dev/null); do
  mkdir -p "$GR_ROOT/$(dirname "$wf")"
  git show "$CODE_SHA:$wf" > "$GR_ROOT/$wf" 2>/dev/null || GR_OK=0
done
if [ "$GR_OK" -eq 1 ] && python3 "$GR_ROOT/tool/release_guard.py" >/dev/null 2>&1; then
  pass "Release Guard على محتوى $CODE_SHA: ناجح"
else
  fail "Release Guard على محتوى $CODE_SHA: يفشل أو تعذّر تجهيزه"
fi
rm -rf "$GR_ROOT"
git show "$CODE_SHA:.github/workflows/build_apk.yml" | grep -qE "gh release create|softprops/action-gh-release|upload-release-asset" \
  && fail "build_apk.yml يحوي خطوة نشر" || pass "build_apk.yml بلا أي خطوة نشر/إصدار"
git show "$CODE_SHA:.github/workflows/build_apk.yml" | grep -q 'branches: \[ "main", "master" \]' \
  && pass "build_apk لا يعمل إلا من main/master أو يدويًا (دفع فرع الدمج لا يبني APK)" || fail "مشغّلات build_apk غير متوقعة"

head_ "5) لا مساس بخلفية/مدفوعات/مزامنة"
# --- F4) أي فشل قراءة = إخفاق صريح، لا «صفر مطابقات» ---
if DIFF_ALL="$(git diff --name-only "$BASE" "$CODE_SHA" 2>/dev/null)"; then
  SUPA=$(printf '%s\n' "$DIFF_ALL" | grep -cE '^(supabase|backend)/')
  [ "$SUPA" -eq 0 ] && pass "لا ملفات supabase/edge/rls في الفرق" || fail "$SUPA ملف خلفي في الفرق"
  PAY=$(printf '%s\n' "$DIFF_ALL" | grep -cE '^(lib/services/(payments|billing|pro)|ios/)')
  [ "$PAY" -eq 0 ] && pass "لا حزم دفع/اشتراك جديدة" || fail "$PAY ملف دفع"
else
  fail "تعذّرت قراءة الفرق بين $BASE و$CODE_SHA — لا يمكن استنتاج أي شيء"
fi
if SYNC_SRC="$(git show "$CODE_SHA:lib/services/sync/sync_engine.dart" 2>/dev/null)"; then
  SYNC_ENABLE=$(printf '%s\n' "$SYNC_SRC" | grep -cE "enabled = true|fromEnvironment\('SYNC")
  [ "$SYNC_ENABLE" -eq 0 ] && pass "لا أي تفعيل للمزامنة أو تجاوز عبر dart-define" || fail "محاولة تفعيل مزامنة"
else
  fail "تعذّرت قراءة sync_engine.dart عند $CODE_SHA — لا استنتاج"
fi
if VJSON="$(git show "$CODE_SHA:version.json" 2>/dev/null)"; then
  NOACT=$(printf '%s\n' "$VJSON" | grep -cE '"apk_url".*/releases/latest')
  [ "$NOACT" -eq 1 ] && pass "version.json كما هو (لا إعلان إصدار جديد)" || fail "version.json غير متوقع"
else
  fail "تعذّرت قراءة version.json عند $CODE_SHA — لا استنتاج"
fi

head_ "6) العدّادات والأحجام"
printf '  INCLUDE=%s · EXCLUDE=%s · DELETE=%s · EXTRA=%s\n' "$INC_N" "$EXC_N" "$DEL_N" "$EXTRA_N"
SZ=$(grep -vE '^#|^$' merge-prep/extra-files.txt | xargs -r du -cb 2>/dev/null | tail -1 | cut -f1)
printf '  حجم الإضافات: %s MB\n' "$(python3 -c "print(round(${SZ:-0}/1048576,2))")"
RAW_ALL=$(git ls-tree -r --name-only "$QA_SHA" qa/evidence-r18 qa/evidence-r19 2>/dev/null | wc -l)
printf '  أدلة R18/R19 عند QA_SHA: %s ملفًا — منقول %s · مستبعد %s\n' "$RAW_ALL" "$EV" "$((RAW_ALL-EV))"

printf '\n'
if [ "$FAIL" -eq 0 ]; then
  printf '\033[32mنتيجة التحقق: كل الفحوصات ناجحة (0 إخفاق).\033[0m\n'
  exit 0
else
  printf '\033[31mنتيجة التحقق: %s إخفاق — لا تُنفّذ make_clean_branch.sh قبل الإصلاح.\033[0m\n' "$FAIL"
  exit 1
fi
