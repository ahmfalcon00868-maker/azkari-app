#!/usr/bin/env bash
# ============================================================================
# make_clean_branch.sh — تجهيز فرع دمج نظيف من main لكود Azkari المختبَر
#
# الترتيب الصارم:
#   1) نسخ الحزمة إلى مجلد مؤقت (لأنها غير موجودة في main).
#   2) قراءة القوائم (INCLUDE من files.tsv · الإضافات من extra-files.txt).
#   3) **كل** الفحوصات قبل أي تغيير حالة: معرّفات ثابتة لا تُتجاوَز (V5) · بيان بلا تكرار (L1) ·
#      وجود الـSHAs · حداثة الأساس مقابل refs/heads/main على origin (F1) ·
#      انحدار 05e4dae من main · نظافة الشجرة (بما فيها الملفات غير المتتبعة) ·
#      خلوّ الاسم محليًا وعلى origin (M4) · Release Guard ·
#      version.json/التحديثات/المزامنة · وجود كل ملف مطلوب في مصدره ·
#      ولا تعارض مع أي ملف غير متتبَّع قد يُستبدل.
#   4) git switch -c  (بعد نجاح كل ما سبق فقط) — مع تراجع تلقائي عند أي فشل لاحق (M3).
#   5) النقل من 05e4dae + الحذف الوحيد + إضافات QA + نسخ الحزمة.
#   6) تحقّق نهائي (تطابق بايتي مع 05e4dae · لا مستبعدات متداخلة (M1) ·
#      المجموعة المرحّلة = المتوقّع بالضبط (M2) · الحرّاس) ثم التزام واحد.
#   7) الدفع/الـPR لا يعملان إلا بأعلام صريحة؛ الدفع بـrefspec صريح و--no-follow-tags (F2)، بلا دمج ولا نشر.
#
# الاستخدام:
#   bash merge-prep/make_clean_branch.sh                      # معاينة فقط (افتراضي)
#   bash merge-prep/make_clean_branch.sh --apply              # إنشاء الفرع والالتزام
#   bash merge-prep/make_clean_branch.sh --apply --push       # + دفع الفرع
#   bash merge-prep/make_clean_branch.sh --apply --push --pr  # + Draft PR
#
# ممنوع تمامًا: الدمج إلى main، النشر، Release، تعديل version.json،
# تفعيل التحديثات أو المزامنة، لمس Supabase/RLS/Edge/PRO/الدفع، حذف أي فرع.
# ============================================================================
set -euo pipefail

# --- معرّفات ثابتة (V5): لا تُقرأ من البيئة ولا تُشتق من HEAD؛ أي محاولة تجاوز تُرفَض ---
ENV_CODE="${CODE_SHA-}"; ENV_QA="${QA_SHA-}"; ENV_BASE="${BASE-}"
readonly CODE_SHA="05e4dae602861dfeafd2ad77ceb627485ccbb936"   # كود التطبيق المختبَر وبُني منه APK
readonly QA_SHA="6c42ce7d4b34fcb7077ad995087a6491423a7b0d"     # رأس فرع التطوير الذي يحمل الأدلة
readonly BASE="origin/main"                                    # أساس الدمج
NEW_BRANCH="${NEW_BRANCH:-merge/azkari-1.1.0-tested-05e4dae}"
APPLY=0; PUSH=0; PR=0

usage() { awk 'NR>1 && /^set -euo/{exit} NR>1{print}' "$0" | sed 's/^# \{0,1\}//' | sed '/^=\{3,\}$/d'; exit 0; }
for a in "$@"; do
  case "$a" in
    --apply)   APPLY=1 ;;
    --push)    PUSH=1 ;;
    --pr)      PR=1 ;;
    -h|--help) usage ;;
    *) printf 'وسيط غير معروف: %s\n' "$a" >&2; exit 2 ;;
  esac
done

# --- تحقّق من توليفات الأعلام **قبل أي عمل** (لا فرع ولا التزام عند خطأ) ---
if [ "$PUSH" -eq 1 ] && [ "$APPLY" -eq 0 ]; then
  printf '\n\033[31m✘ توقّف: --push يتطلب --apply — لم يُغيَّر شيء\033[0m\n' >&2; exit 2
fi
if [ "$PR" -eq 1 ] && [ "$PUSH" -eq 0 ]; then
  printf '\n\033[31m✘ توقّف: --pr يتطلب --push (و--apply) — لم يُغيَّر شيء\033[0m\n' >&2; exit 2
fi

ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT"
say() { printf '\n\033[1m== %s\033[0m\n' "$*"; }
ok()  { printf '  \033[32m✔\033[0m %s\n' "$*"; }
warn(){ printf '  \033[33m!\033[0m %s\n' "$*"; }
die() { printf '\n\033[31m✘ توقّف: %s\033[0m\n' "$*" >&2; exit 1; }

# --- V5) رفض صريح لأي محاولة تجاوز للمعرّفات عبر البيئة (لا مفتاح تجاوز ولا استثناء) ---
[ -z "$ENV_CODE" ] || [ "$ENV_CODE" = "$CODE_SHA" ] || die "CODE_SHA ثابت ولا يُتجاوَز بمتغيّر بيئة — طُلب: $ENV_CODE · المثبَّت: $CODE_SHA"
[ -z "$ENV_QA"   ] || [ "$ENV_QA"   = "$QA_SHA"   ] || die "QA_SHA ثابت ولا يُتجاوَز بمتغيّر بيئة — طُلب: $ENV_QA · المثبَّت: $QA_SHA"
[ -z "$ENV_BASE" ] || [ "$ENV_BASE" = "$BASE"     ] || die "BASE ثابت ولا يُتجاوَز بمتغيّر بيئة — طُلب: $ENV_BASE · المثبَّت: $BASE"
[ -z "${ALLOW_UNPINNED_SHA-}" ] || die "ALLOW_UNPINNED_SHA لم يعد معروفًا: المعرّفات ثابتة في الكود ولا مفتاح تجاوز"
ok "المعرّفات ثابتة: CODE_SHA=${CODE_SHA:0:7} · QA_SHA=${QA_SHA:0:7} · BASE=$BASE (لا تجاوز بيئي)"

# ------------------------------------------------- 1) نسخ الحزمة لمجلد مؤقت
SRC_PREP="$ROOT/merge-prep"
[ -f "$SRC_PREP/files.tsv" ]       || die "merge-prep/files.tsv مفقود — شغّل من جذر المستودع"
[ -f "$SRC_PREP/extra-files.txt" ] || die "merge-prep/extra-files.txt مفقود"
TMPPREP="$(mktemp -d)"
ORIG_REF="$(git -C "$ROOT" symbolic-ref --short -q HEAD || true)"
CREATED=0; COMMITTED=0

# --- F3) تراجع غير مدمّر: لا reset/switch -f إلا بعد إثبات أن كل تغيير من إنشاء السكربت ---
cleanup(){
  local rc=$?
  rm -rf "${TMPPREP-}"
  if [ "$rc" -ne 0 ] && [ "${CREATED:-0}" -eq 1 ] && [ "${COMMITTED:-0}" -eq 0 ]; then
    if [ -z "${ALLOWED_FILE-}" ] || [ ! -s "${ALLOWED_FILE-}" ] \
       || [ -z "${IGN_BASE_FILE-}" ] || [ ! -f "${IGN_BASE_FILE-}" ] \
       || [ -z "${UNT_BASE_FILE-}" ] || [ ! -f "${UNT_BASE_FILE-}" ]; then
      printf '\n\033[31m✘ تراجع مؤجَّل: قوائم التحقّق (المسموح / لقطة المتجاهَلة) غير متاحة — لم أمسح شيئًا\033[0m\n' >&2
      exit "$rc"
    fi
    CHANGED="$(mktemp)"; TREE_OK=1
    git -C "$ROOT" diff --name-only "$BASE" > "$CHANGED" 2>/dev/null || TREE_OK=0
    if [ "$TREE_OK" -eq 1 ]; then
      if UNT_RAW="$(git -C "$ROOT" ls-files --others --exclude-standard 2>/dev/null)"; then
        UNT_NOW="$(mktemp)"
        printf '%s\n' "$UNT_RAW" | sed '/^$/d' | sort -u > "$UNT_NOW"
        comm -23 "$UNT_NOW" "$UNT_BASE_FILE" >> "$CHANGED"
        rm -f "$UNT_NOW"
      else
        TREE_OK=0
      fi
    fi
    # الملفات المتجاهَلة الجديدة (لم تكن في لقطة ما قبل التنفيذ) تُحسب أيضًا ضمن التغييرات
    if [ "$TREE_OK" -eq 1 ]; then
      if IGN_RAW="$(git -C "$ROOT" ls-files --others --ignored --exclude-standard 2>/dev/null)"; then
        IGN_NOW="$(mktemp)"
        printf '%s\n' "$IGN_RAW" | sed '/^$/d' | sort -u > "$IGN_NOW"
        comm -23 "$IGN_NOW" "$IGN_BASE_FILE" >> "$CHANGED"
        rm -f "$IGN_NOW"
      else
        TREE_OK=0
      fi
    fi
    if [ "$TREE_OK" -eq 0 ]; then
      rm -f "$CHANGED"
      printf '\n\033[31m✘ تراجع مؤجَّل: تعذّرت قراءة حالة الشجرة — تركتُ كل شيء كما هو\033[0m\n' >&2
      exit "$rc"
    fi
    sort -u -o "$CHANGED" "$CHANGED"
    STRAY="$(comm -23 "$CHANGED" "$ALLOWED_FILE")"
    rm -f "$CHANGED"
    if [ -n "$STRAY" ]; then
      printf '\n\033[31m✘ تراجع مُلغى (F3): مسارات لا أنشأها السكربت — لن أمسح شيئًا\033[0m\n' >&2
      printf '%s\n' "$STRAY" | sed 's/^/    /' >&2
      printf '\033[33m! الفرع %s وكل التغييرات باقية — راجعها يدويًا\033[0m\n' "$NEW_BRANCH" >&2
      exit "$rc"
    fi
    printf '\n\033[33m! تراجع آمن (F3): كل التغييرات من إنشاء السكربت — تنظيف\033[0m\n' >&2
    if ! git -C "$ROOT" reset -q --hard; then
      printf '\033[31m✘ فشل reset — الحالة كما هي\033[0m\n' >&2; exit "$rc"
    fi
    if [ -n "$ORIG_REF" ]; then
      git -C "$ROOT" switch -q "$ORIG_REF" || printf '\033[31m✘ فشل العودة إلى %s — الفرع باقٍ\033[0m\n' "$ORIG_REF" >&2
    else
      git -C "$ROOT" switch -q --detach "$BASE" || printf '\033[31m✘ فشل detach — الفرع باقٍ\033[0m\n' >&2
    fi
    git -C "$ROOT" branch -D "$NEW_BRANCH" >/dev/null 2>&1 \
      || printf '\033[33m! لم يُحذف الفرع %s تلقائيًا — احذفه يدويًا بعد المراجعة\033[0m\n' "$NEW_BRANCH" >&2
    printf '\033[33m! لم يُدفع شيء — تحقّق من: git status\033[0m\n' >&2
  fi
  exit "$rc"
}
trap cleanup EXIT
cp -a "$SRC_PREP"/. "$TMPPREP"/
PREP="$TMPPREP"

# --------------------------------------------------------- 2) قراءة القوائم
mapfile -t INC   < <(awk -F'\t' '$3=="INCLUDE"{print $2}' "$PREP/files.tsv")
mapfile -t EXTRA < <(grep -vE '^#|^$' "$PREP/extra-files.txt")
[ "${#INC[@]}"   -gt 0 ] || die "قائمة INCLUDE فارغة"
[ "${#EXTRA[@]}" -gt 0 ] || die "قائمة الإضافات فارغة"

# --- L1) رفض تكرار المسارات أو الصفوف، ورفض تداخل INCLUDE مع الإضافات ---
DUP_P="$(tail -n +2 "$PREP/files.tsv" | cut -f2 | sed '/^$/d' | sort | uniq -d)"
[ -z "$DUP_P" ] || die "مسارات مكرّرة في files.tsv — تُرفض ولا تُزال تلقائيًا: $(printf '%s ' $DUP_P)"
DUP_R="$(tail -n +2 "$PREP/files.tsv" | sed '/^$/d' | sort | uniq -d)"
[ -z "$DUP_R" ] || die "صفوف مكرّرة حرفيًا في files.tsv: $(printf '%s ' "$DUP_R" | cut -c1-120)"
OVL="$(comm -12 <(printf '%s\n' "${INC[@]}" | sort -u) <(printf '%s\n' "${EXTRA[@]}" | sort -u))"
[ -z "$OVL" ] || die "مسار موجود في INCLUDE وفي الإضافات معًا: $(printf '%s ' $OVL)"
ok "البيان بلا تكرار (${#INC[@]} INCLUDE · ${#EXTRA[@]} إضافة · لا تداخل)"

# --- F3) قائمة المسارات المتوقعة للفرع الجديد (تُستخدم في M2 والتراجع) ---
if ! BASE_FILES="$(git ls-tree -r --name-only "$BASE")"; then
  die "تعذّرت قراءة شجرة الأساس $BASE — لا تُكمل"
fi
# --- F3) قائمتان دقيقتان:
#   EXPECTED_FILE = المحتوى النهائي (كل الأساس − المحذوف ∪ المضاف) — تُستخدم في M2
#   ALLOWED_FILE  = المسارات التي يغيّرها السكربت فعلًا فقط (المضاف ∪ المحذوف) — تُستخدم في التراجع
mapfile -t DEL < <(awk -F'\t' '$3=="DELETE"{print $2}' "$PREP/files.tsv" | sed '/^$/d')
[ "${#DEL[@]}" -gt 0 ] || die "لا صف DELETE في files.tsv — الحزمة تتوقّع حذفًا صريحًا واحدًا على الأقل"
for p in "${DEL[@]}"; do
  git cat-file -e "$BASE:$p" 2>/dev/null || die "مسار DELETE غير موجود في الأساس: $p — لا تُكمل"
  git cat-file -e "$CODE_SHA:$p" 2>/dev/null && die "مسار DELETE موجود عند $CODE_SHA: $p — تناقض في البيان"
done
EXPECTED_FILE="$(mktemp)"; ALLOWED_FILE="$(mktemp)"; ADDED_FILE="$(mktemp)"; DEL_FILE="$(mktemp)"
printf '%s\n' "$DEL" | sort -u > "$DEL_FILE"
printf '%s\n' "$BASE_FILES" | sed '/^$/d' | sort -u | comm -23 - "$DEL_FILE" > "$EXPECTED_FILE"
{
  printf '%s\n' "${INC[@]}" "${EXTRA[@]}"
  for f in README.md MERGE_REPORT.md PR_BODY.md files.tsv extra-files.txt make_clean_branch.sh verify.sh; do
    printf 'merge-prep/%s\n' "$f"
  done
} | sed '/^$/d' | sort -u > "$ADDED_FILE"
cat "$ADDED_FILE" "$DEL_FILE" | sed '/^$/d' | sort -u > "$ALLOWED_FILE"
cat "$EXPECTED_FILE" "$ADDED_FILE" | sed '/^$/d' | sort -u > "$EXPECTED_FILE.new" && mv "$EXPECTED_FILE.new" "$EXPECTED_FILE"
rm -f "$ADDED_FILE"
[ -s "$EXPECTED_FILE" ] || die "قائمة المسارات المتوقعة فارغة — لا تُكمل"
[ -s "$ALLOWED_FILE" ]  || die "قائمة المسارات المسموح تغييرها فارغة — لا تُكمل"
ok "قائمتان دقيقتان: متوقّع $(wc -l < "$EXPECTED_FILE") · مسموح $(wc -l < "$ALLOWED_FILE") (منها ${#DEL[@]} محذوفًا)"
# --- F3) لقطتان قبل أي تغيير: غير المتتبَّع والمتجاهَل — أي ظهور جديد لاحقًا يُعد تغييرًا غريبًا ---
IGN_BASE_FILE="$(mktemp)"; UNT_BASE_FILE="$(mktemp)"
if ! git ls-files --others --ignored --exclude-standard 2>/dev/null | sed '/^$/d' | sort -u > "$IGN_BASE_FILE"; then
  IGN_BASE_FILE=""; UNT_BASE_FILE=""; die "تعذّرت قراءة لقطة الملفات المتجاهَلة — لا تُكمل"
fi
if ! git ls-files --others --exclude-standard 2>/dev/null | sed '/^$/d' | sort -u > "$UNT_BASE_FILE"; then
  IGN_BASE_FILE=""; UNT_BASE_FILE=""; die "تعذّرت قراءة لقطة الملفات غير المتتبَّعة — لا تُكمل"
fi
ok "لقطتان قبل التنفيذ: غير متتبَّع $(wc -l < "$UNT_BASE_FILE") · متجاهَل $(wc -l < "$IGN_BASE_FILE")"

# ------------------------------------- 3) كل الفحوصات قبل أي تغيير حالة
say "1/6 فحوصات أولية (كلها قبل أي تعديل)"
# --- M5) جلب عند الحاجة فقط وبلا وسوم: المعاينة لا تُغيّر أي مرجع بلا ضرورة ---
NEED_FETCH=0
for r in "$CODE_SHA" "$QA_SHA" "$BASE"; do
  git rev-parse --verify -q "${r}^{commit}" >/dev/null || NEED_FETCH=1
done
if [ "$NEED_FETCH" -eq 1 ]; then git fetch -q --no-tags origin; fi
git rev-parse --verify -q "${CODE_SHA}^{commit}" >/dev/null || die "CODE_SHA غير موجود: $CODE_SHA"
git rev-parse --verify -q "${QA_SHA}^{commit}"   >/dev/null || die "QA_SHA غير موجود: $QA_SHA"
git rev-parse --verify -q "${BASE}^{commit}"     >/dev/null || die "الأساس غير موجود: $BASE"
ok "CODE_SHA=${CODE_SHA:0:7} · QA_SHA=${QA_SHA:0:7} (مُثبَّت) · BASE=$(git rev-parse --short "$BASE")"

git merge-base --is-ancestor "$BASE" "$CODE_SHA" \
  || die "$CODE_SHA ليس منحدرًا من $BASE ⇒ تعارض تاريخي. لا تُكمل يدويًا؛ أبلغ."
ok "الكود المختبَر منحدر من الأساس (لا تعارض بنيوي)"

# نظافة الشجرة: تشمل كل غير المتتبَّع. يُستثنى فقط "غير المتتبَّع تحت merge-prep/" (مصدر الحزمة نفسه)
# ولا تُستثنى تعديلات الملفات المتتبَّعة ولا أي مجلد آخر.
if ! STATUS_ALL="$(git status --porcelain -uall)"; then
  die "تعذّرت قراءة حالة الشجرة (git status) — لا تُكمل"
fi
DIRTY="$(printf '%s\n' "$STATUS_ALL" | sed '/^$/d' | grep -v '^?? merge-prep/' || :)"
[ -z "$DIRTY" ] || die "شجرة العمل غير نظيفة (بما فيها غير المتتبعة) — نظّفها أولًا:
$DIRTY"
ok "شجرة العمل نظيفة (لا تعديل متتبَّع · لا غير متتبَّع خارج merge-prep/)"

git rev-parse --verify -q "refs/heads/$NEW_BRANCH" >/dev/null \
  && die "الفرع موجود مسبقًا: $NEW_BRANCH (لم يُحذف شيء — اختر NEW_BRANCH آخر)"
ok "اسم الفرع متاح محليًا: $NEW_BRANCH"

# --- M4) لا تُدفع إلى فرع بعيد قائم بنفس الاسم ---
LR_RC=0
git ls-remote --exit-code --heads origin "$NEW_BRANCH" >/dev/null 2>&1 || LR_RC=$?
if [ "$LR_RC" -eq 0 ]; then
  die "الاسم موجود مسبقًا على origin: $NEW_BRANCH — لن أدفع إلى فرع قائم؛ اختر NEW_BRANCH آخر"
elif [ "$LR_RC" -ne 2 ]; then
  die "تعذّر التحقّق من وجود الفرع على origin (rc=$LR_RC) — لا تُكمل بلا تحقّق"
fi
ok "الاسم غير مستخدم على origin أيضًا"

# --- F1) حداثة الأساس: رأس refs/heads/main على origin مقابل origin/main المحلي (بلا تحديث تلقائي) ---
REMOTE_MAIN=""
if ! REMOTE_MAIN="$(git ls-remote origin refs/heads/main 2>/dev/null | cut -f1)"; then
  die "تعذّر الاتصال بـ origin لقراءة refs/heads/main — لا تنفيذ بلا تحقّق من الأساس"
fi
[ -n "$REMOTE_MAIN" ] || die "لم يُعِد origin رأسًا لـ refs/heads/main — لا تنفيذ بلا تحقّق"
LOCAL_MAIN="$(git rev-parse "$BASE" 2>/dev/null)" || die "تعذّر قراءة $BASE محليًا"
[ "$REMOTE_MAIN" = "$LOCAL_MAIN" ] \
  || die "origin/main المحلي ($LOCAL_MAIN) لا يطابق رأس الريموت ($REMOTE_MAIN) — نفّذ: git fetch origin main (لن أُحدّث المرجع تلقائيًا)"
ok "الأساس حديث: origin/main = ${LOCAL_MAIN:0:7} = رأس الريموت"

# (F6) على أساس نظيف قد لا يوجد tool/ (يأتي من CODE_SHA) — الفحص الإلزامي يجري بعد النقل
if [ -f tool/release_guard.py ]; then
  python3 tool/release_guard.py >/dev/null || die "tool/release_guard.py يفشل على الشجرة الحالية"
  ok "Release guard ناجح (على شجرة العمل)"
else
  warn "تخطّي Release Guard على شجرة العمل: tool/ غير موجود في $BASE — سيُفحص إلزاميًا بعد النقل"
fi

git show "$CODE_SHA:version.json" | diff -q - <(git show "$BASE:version.json") >/dev/null \
  || die "version.json تغيّر في $CODE_SHA — لا يُسمح بذلك"
git show "$CODE_SHA:lib/services/update_service.dart" | grep -q 'kUpdatesEnabled = false' \
  || die "kUpdatesEnabled ليس false عند $CODE_SHA"
git show "$CODE_SHA:lib/services/update_service.dart" \
  | grep -q "bool.fromEnvironment('AZKARI_ALLOW_UPDATES', defaultValue: false)" \
  || die "حماية AZKARI_ALLOW_UPDATES مفقودة أو مفعّلة"
git show "$CODE_SHA:lib/services/sync/sync_engine.dart" | grep -q 'static bool enabled = false;' \
  || die "SyncFlags.enabled ليس false عند $CODE_SHA"
ok "version.json مطابق للأساس · kUpdatesEnabled=false · AZKARI_ALLOW_UPDATES معطّل · SyncFlags=false"

MISSING=0
for p in "${INC[@]}"; do
  git cat-file -e "$CODE_SHA:$p" 2>/dev/null || { printf '    مفقود عند CODE_SHA: %s\n' "$p"; MISSING=$((MISSING+1)); }
done
[ "$MISSING" -eq 0 ] || die "$MISSING ملفًا من INCLUDE غير موجود عند CODE_SHA"
ok "كل ملفات INCLUDE (${#INC[@]}) موجودة عند CODE_SHA"

MISSING=0
for p in "${EXTRA[@]}"; do
  git cat-file -e "$QA_SHA:$p" 2>/dev/null || { printf '    مفقود عند QA_SHA: %s\n' "$p"; MISSING=$((MISSING+1)); }
done
[ "$MISSING" -eq 0 ] || die "$MISSING ملفًا من الإضافات غير موجود عند QA_SHA=${QA_SHA:0:7}"
ok "كل ملفات الإضافات (${#EXTRA[@]}) موجودة عند QA_SHA"

# --- CLASH) لا استبدال صامت لملف غير متتبَّع ولا لملف متجاهَل على مسار هدف ---
CLASH=0
for p in "${INC[@]}" "${EXTRA[@]}"; do
  if ! UNT="$(git ls-files --others --exclude-standard -- "$p")"; then
    die "تعذّر فحص الملفات غير المتتبَّعة عند $p — لا تُكمل"
  fi
  if ! IGN="$(git ls-files --others --ignored --exclude-standard -- "$p")"; then
    die "تعذّر فحص الملفات المتجاهَلة عند $p — لا تُكمل"
  fi
  [ -z "$UNT" ] || { printf '    ملف غير متتبَّع سيمنع/يُستبدل: %s\n' "$p"; CLASH=$((CLASH+1)); }
  [ -z "$IGN" ] || { printf '    ملف متجاهَل سيُستبدل بصمت: %s\n' "$p"; CLASH=$((CLASH+1)); }
done
[ "$CLASH" -eq 0 ] || die "$CLASH مسارًا متعارضًا (غير متتبَّع أو متجاهَل) — لن أستبدل أي ملف"
ok "لا تعارض مع أي ملف غير متتبَّع أو متجاهَل على مسارات النقل"

# ------------------------------------------------------------ 4) الفرع الجديد
say "2/6 إنشاء الفرع من الأساس (بعد نجاح كل الفحوصات)"
if [ "$APPLY" -eq 1 ]; then
  git switch -c "$NEW_BRANCH" "$BASE"
  CREATED=1
  ok "أُنشئ الفرع $NEW_BRANCH من $BASE — لم يُحذف ولم يُعدّل أي فرع آخر"
else
  warn "معاينة: كان سيُنشأ $NEW_BRANCH من $BASE (نفّذ بـ --apply)"
fi

# ------------------------------------------------------ 5) النقل والالتزام
say "3/6 نقل كود $CODE_SHA المشمول (${#INC[@]} ملفًا)"
if [ "$APPLY" -eq 1 ]; then
  git checkout "$CODE_SHA" -- "${INC[@]}"
  ok "نُقل ${#INC[@]} ملفًا (كود + اختبارات + Android + CI + tool + docs)"
else
  warn "معاينة: كان سيُنقل ${#INC[@]} ملفًا"
fi

say "4/6 الحذف الوحيد + إضافات QA (${#EXTRA[@]} ملفًا) + نسخ الحزمة"
if [ "$APPLY" -eq 1 ]; then
  for p in "${DEL[@]}"; do git rm -q -- "$p"; done
  for p in "${EXTRA[@]}"; do git checkout "$QA_SHA" -- "$p"; done
  mkdir -p merge-prep
  PKG=(README.md MERGE_REPORT.md PR_BODY.md files.tsv extra-files.txt make_clean_branch.sh verify.sh)
  for f in "${PKG[@]}"; do cp "$PREP/$f" "merge-prep/$f" || die "تعذّر نسخ merge-prep/$f — لا التزام"; done
  chmod +x merge-prep/make_clean_branch.sh merge-prep/verify.sh
  PKG_PATHS=(); for f in "${PKG[@]}"; do PKG_PATHS+=("merge-prep/$f"); done
  git add -A -f -- "${PKG_PATHS[@]}" || die "تعذّر تجهيز ملفات الحزمة — لا التزام"
  ok "حُذف test/widget_test.dart · نُقلت ${#EXTRA[@]} وثيقة/دليلًا · نُسخت الحزمة (7 ملفات)"

  # --- M2) المجموعة المرحّلة = المتوقّع بالضبط: لا ملف زائد ولا ناقص ---
  ACTUAL="$(mktemp)"
  if ! STAGED="$(git ls-files)"; then
    rm -f "$ACTUAL"; die "تعذّرت قراءة الفهرس (git ls-files) — لا التزام"
  fi
  printf '%s\n' "$STAGED" | sed '/^$/d' | sort -u > "$ACTUAL"
  if ! diff -q "$EXPECTED_FILE" "$ACTUAL" >/dev/null; then
    printf '    فروق عن المتوقّع (− متوقّع / + مرحّل):\n'
    diff "$EXPECTED_FILE" "$ACTUAL" | sed -n '1,20p' | sed 's/^/    /'
    rm -f "$ACTUAL"
    die "المجموعة المرحّلة لا تطابق المتوقّع (M2) — لم يُنشأ التزام"
  fi
  STAGED_N=$(wc -l < "$ACTUAL")
  rm -f "$ACTUAL"
  ok "المجموعة المرحّلة = المتوقّع بالضبط ($STAGED_N ملفًا)"
else
  warn "معاينة: كان سيُحذف widget_test.dart · ويُنقل ${#EXTRA[@]} ملفًا · وتُنسخ الحزمة"
fi

# -------------------------------------------------------- 6) تحقّق نهائي
say "5/6 تحقّق نهائي"
if [ "$APPLY" -eq 1 ]; then
  for bad in "qa/runs/" "qa/trigger/" "docs/backup/" "qa/scenarios/" "tool/qa/"; do
    LS_OUT=""
    if ! LS_OUT="$(git ls-files -- "$bad" ":(glob)${bad}**" 2>&1)"; then
      die "تعذّر فحص المسارات المستبعدة ($bad) — لا تُكمل: ${LS_OUT:0:160}"
    fi
    [ -z "$LS_OUT" ] || die "دخل مسار مستبعد: $(printf '%s\n' "$LS_OUT" | head -n 1) ($bad) — ألغِ الفرع وراجع files.tsv"
  done
  ok "لا qa/runs · qa/trigger · qa/scenarios · tool/qa · docs/backup (بما فيها الملفات المتداخلة)"

  git show "HEAD:version.json" | diff -q - <(git show "$BASE:version.json") >/dev/null \
    || die "version.json تغيّر بعد النقل"
  grep -q 'kUpdatesEnabled = false' lib/services/update_service.dart || die "kUpdatesEnabled تغيّر"
  grep -q 'static bool enabled = false;' lib/services/sync/sync_engine.dart || die "SyncFlags تغيّر"
  python3 tool/release_guard.py >/dev/null || die "Release guard يفشل بعد النقل"
  ok "version.json لم يتغيّر · الحرّاس سليمة"

  if [ -n "$(git diff --name-only "$CODE_SHA" -- lib test pubspec.yaml pubspec.lock android_custom)" ]; then
    printf '    فروق عن %s:\n' "$CODE_SHA"; git diff --stat "$CODE_SHA" -- lib test pubspec.yaml pubspec.lock android_custom
    die "كود التطبيق لا يطابق $CODE_SHA"
  fi
  ok "كود التطبيق مطابق بايت-ببايت لـ ${CODE_SHA:0:7}"

  CHANGED=$(git diff --cached --name-status "$BASE" | wc -l)
  printf '  عدد التغييرات المرحّلة عن الأساس: %s\n' "$CHANGED"

  git commit -q -m "merge-prep: كود التطبيق المختبَر $CODE_SHA (lib + test + android_custom + CI + tool) بلا qa/runs أو أدلة خام

الكود المصدري مطابق بايت-ببايت لـ $CODE_SHA الذي بُني منه APK
sha256=66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416
وشُغّل عليه: analyze + 285 اختبارًا + Release Guard (run 46708489470).

مستبعد: qa/runs (142) · qa/scenarios · tool/qa · qa/trigger · docs/backup.
مضمّن: 9 تقارير QA + 41 ملف دليل مرجعي (summary.json + results.md + لقطات مفتاحية).

بلا دمج، بلا نشر، بلا تغيير version.json، بلا تفعيل تحديثات أو مزامنة."
  COMMITTED=1
  ok "التزام واحد أُنشئ: $(git rev-parse --short HEAD)"
  printf '  إحصاء: '; git show --stat --oneline HEAD | tail -1
else
  warn "معاينة: لم يُغيَّر شيء. نفّذ بـ --apply لإنشاء الفرع فعليًا."
fi

# --------------------------------------------------------- 7) الخطوات التالية
say "6/6 الخطوات التالية (لا تُنفَّذ تلقائيًا)"
cat <<EOF
  1) مراجعة محلية:  git log --oneline $BASE..$NEW_BRANCH | head
                     git diff --stat $BASE..$NEW_BRANCH | tail -1
  2) دفع الفرع:      bash merge-prep/make_clean_branch.sh --apply --push
  3) Draft PR:       gh pr create --draft --base main --head $NEW_BRANCH \\
                        --title "merge-prep: كود Azkari المختبَر 05e4dae (Draft)" \\
                        --body-file merge-prep/PR_BODY.md
  4) CI سيعمل تلقائيًا على الـPR: analyze · 285 اختبارًا · Release guard
  5) لا دمج ولا نشر قبل موافقة صريحة مكتوبة.
EOF
if [ "$PUSH" -eq 1 ]; then
  say "دفع الفرع (refspec صريح فقط)"
  git push --no-follow-tags -u origin "refs/heads/${NEW_BRANCH}:refs/heads/${NEW_BRANCH}" \
    || die "فشل الدفع — لم يُغيَّر شيء على الريموت"
  ok "دُفع ${NEW_BRANCH} وحده (‎--no-follow-tags · لا فروع/وسوم أخرى · لا دمج ولا نشر)"
fi
if [ "$PR" -eq 1 ]; then
  say "فتح Draft PR"
  gh pr create --draft --base main --head "$NEW_BRANCH" \
    --title "merge-prep: كود Azkari المختبَر 05e4dae (Draft — للمراجعة فقط)" \
    --body-file merge-prep/PR_BODY.md
fi
say "انتهى — لا دمج ولا نشر."
