#!/usr/bin/env bash
# ============================================================================
# make_clean_branch.sh — تجهيز فرع دمج نظيف من main لكود Azkari المختبَر
#
# ما يفعله (بالترتيب):
#   1) فحوصات أولية: وجود الـSHAs، انحدار 05e4dae من main، نظافة الشجرة،
#      عدم وجود الفرع مسبقًا، وحرّاس الإصدار (كذلك version.json و SyncFlags).
#   2) إنشاء الفرع من origin/main.
#   3) نقل ملفات CODE_SHA المشمولة فقط (merge-prep/files.tsv → INCLUDE).
#   4) تنفيذ الحذف الوحيد: test/widget_test.dart.
#   5) نقل تقارير/ملخصات الأدلة من رأس فرع التطوير (merge-prep/extra-files.txt).
#   6) تحقّق نهائي: عدد الملفات، غياب qa/runs وqa/trigger وdocs/backup،
#      تطابق version.json مع main، الحرّاس الثلاثة، ثم التزام واحد.
#   7) طباعة الخطوات التالية (دفع + Draft PR) — لا تُنفَّذ إلا بطلب صريح.
#
# الاستخدام:
#   bash merge-prep/make_clean_branch.sh                 # معاينة فقط (افتراضي، لا تغيير)
#   bash merge-prep/make_clean_branch.sh --apply         # إنشاء الفرع والالتزام
#   bash merge-prep/make_clean_branch.sh --apply --push  # + دفع الفرع
#   bash merge-prep/make_clean_branch.sh --apply --push --pr   # + Draft PR
#   bash merge-prep/make_clean_branch.sh --apply --no-summary  # بلا summary.json (أخف)
#
# ممنوع تمامًا في هذا السكربت: الدمج إلى main، النشر، إنشاء Release،
# تعديل version.json، تفعيل التحديثات أو المزامنة، لمس Supabase/RLS/Edge/PRO/الدفع.
# ============================================================================
set -euo pipefail

CODE_SHA="${CODE_SHA:-05e4dae602861dfeafd2ad77ceb627485ccbb936}"
QA_SHA="${QA_SHA:-}"                      # افتراضيًا رأس الفرع الحالي
BASE="${BASE:-origin/main}"
NEW_BRANCH="${NEW_BRANCH:-merge/azkari-1.1.0-tested-05e4dae}"
WITH_SUMMARY="${WITH_SUMMARY:-1}"
APPLY=0; PUSH=0; PR=0

usage() { sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'; exit 0; }
for a in "$@"; do
  case "$a" in
    --apply)      APPLY=1 ;;
    --push)       PUSH=1 ;;
    --pr)         PR=1 ;;
    --no-summary) WITH_SUMMARY=0 ;;
    -h|--help)    usage ;;
    *) printf 'وسيط غير معروف: %s\n' "$a" >&2; exit 2 ;;
  esac
done

ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT"
say() { printf '\n\033[1m== %s\033[0m\n' "$*"; }
ok()  { printf '  \033[32m✔\033[0m %s\n' "$*"; }
warn(){ printf '  \033[33m!\033[0m %s\n' "$*"; }
die() { printf '\n\033[31m✘ توقّف: %s\033[0m\n' "$*" >&2; exit 1; }

SRC_ROOT="$(git rev-parse --show-toplevel)"
PREP="$SRC_ROOT/merge-prep"
[ -f "$PREP/files.tsv" ]       || die "شغّل السكربت من جذر المستودع (merge-prep/files.tsv مفقود)"
[ -f "$PREP/extra-files.txt" ] || die "merge-prep/extra-files.txt مفقود"

# تُمحى ملفات الحزمة من القرص عند تبديل الفرع (ليست في main) — فتُنسخ أولًا خارج المستودع
TMPPREP="$(mktemp -d)"
trap 'rm -rf "$TMPPREP"' EXIT
cp -a "$PREP"/. "$TMPPREP"/
PREP="$TMPPREP"

QA_SHA="${QA_SHA:-$(git rev-parse HEAD)}"

# ---------------------------------------------------------------- 1) فحوصات
say "1/7 فحوصات أولية"
git fetch -q origin --tags
git rev-parse --verify -q "${CODE_SHA}^{commit}" >/dev/null || die "CODE_SHA غير موجود محليًا: $CODE_SHA"
git rev-parse --verify -q "${QA_SHA}^{commit}"   >/dev/null || die "QA_SHA غير موجود: $QA_SHA"
git rev-parse --verify -q "${BASE}^{commit}"     >/dev/null || die "الأساس غير موجود: $BASE"
ok "CODE_SHA=$CODE_SHA"
ok "QA_SHA=$QA_SHA"
ok "BASE=$BASE ($(git rev-parse --short "$BASE"))"

git merge-base --is-ancestor "$BASE" "$CODE_SHA" \
  || die "$CODE_SHA ليس منحدرًا من $BASE ⇒ تعارض تاريخي. لا تُكمل يدويًا؛ أبلغ."
ok "الكود المختبَر منحدر من الأساس (لا تعارض بنيوي)"

[ -z "$(git status --porcelain --untracked-files=no)" ] || die "توجد تعديلات غير مُودَعة على ملفات متتبَّعة — نظّفها أولًا"
ok "شجرة العمل نظيفة"

if git rev-parse --verify -q "refs/heads/$NEW_BRANCH" >/dev/null; then
  die "الفرع موجود مسبقًا: $NEW_BRANCH (لم يُحذف شيء — اختر NEW_BRANCH آخر)"
fi
ok "اسم الفرع متاح: $NEW_BRANCH"

python3 tool/release_guard.py >/dev/null || die "tool/release_guard.py يفشل على الشجرة الحالية"
ok "Release guard ناجح"

git show "$CODE_SHA:version.json" | diff -q - <(git show "$BASE:version.json") >/dev/null \
  || die "version.json تغيّر في $CODE_SHA — لا يُسمح بذلك"
ok "version.json مطابق للأساس (لا إعلان إصدار)"

git show "$CODE_SHA:lib/services/update_service.dart" | grep -q 'kUpdatesEnabled = false' \
  || die "kUpdatesEnabled ليس false عند $CODE_SHA"
ok "kUpdatesEnabled = false"

git show "$CODE_SHA:lib/services/update_service.dart" | grep -q "bool.fromEnvironment('AZKARI_ALLOW_UPDATES', defaultValue: false)" \
  || die "حماية AZKARI_ALLOW_UPDATES مفقودة أو مفعّلة"
ok "AZKARI_ALLOW_UPDATES غير مفعّل افتراضيًا"

git show "$CODE_SHA:lib/services/sync/sync_engine.dart" | grep -q 'static bool enabled = false;' \
  || die "SyncFlags.enabled ليس false عند $CODE_SHA"
ok "SyncFlags.enabled = false (لا مزامنة)"

# ---------------------------------------------------------- 2) الفرع الجديد
say "2/7 إنشاء الفرع من الأساس"
if [ "$APPLY" -eq 1 ]; then
  git switch -c "$NEW_BRANCH" "$BASE"
  ok "أُنشئ الفرع $NEW_BRANCH من $BASE"
else
  warn "معاينة: كان سيُنشأ الفرع $NEW_BRANCH من $BASE (نفّذ بـ --apply)"
fi

# ------------------------------------------------------- 3) كود CODE_SHA
say "3/7 نقل ملفات الكود المشمولة من $CODE_SHA"
mapfile -t INC < <(awk -F'\t' '$3=="INCLUDE"{print $2}' "$PREP/files.tsv")
[ "${#INC[@]}" -gt 0 ] || die "قائمة INCLUDE فارغة"
INCLUDE_SUMMARY=1
if [ "$WITH_SUMMARY" -eq 0 ]; then
  # استبعاد summary.json من ملفات QA فقط (ليست في INCLUDE أصلًا؛ هذا للتوضيح)
  INCLUDE_SUMMARY=0
fi
if [ "$APPLY" -eq 1 ]; then
  git checkout "$CODE_SHA" -- "${INC[@]}"
  ok "نُقل ${#INC[@]} ملفًا (كود + اختبارات + Android + CI + tool + docs)"
else
  warn "معاينة: كان سيُنقل ${#INC[@]} ملفًا من $CODE_SHA"
fi

say "4/7 تنفيذ الحذف الوحيد: test/widget_test.dart"
if [ "$APPLY" -eq 1 ]; then
  git rm -q test/widget_test.dart
  ok "حُذف test/widget_test.dart (استُبدلت تغطيته باختبارات أوسع)"
else
  warn "معاينة: كان سيُحذف test/widget_test.dart"
fi

# ------------------------------------------- 5) تقارير وأدلة من QA_SHA
say "5/7 نقل التقارير وملخصات الأدلة من $QA_SHA"
mapfile -t EXTRA < <(grep -vE '^#|^$' "$PREP/extra-files.txt")
if [ "$WITH_SUMMARY" -eq 0 ]; then
  mapfile -t EXTRA < <(printf '%s\n' "${EXTRA[@]}" | grep -v '/summary\.json$')
  warn "--no-summary: استُبعدت ملفات summary.json (تقليل الحجم)"
fi
# تحقّق مسبق: كل ملف موجود عند QA_SHA
for p in "${EXTRA[@]}"; do
  git cat-file -e "$QA_SHA:$p" 2>/dev/null || die "ملف غير موجود عند $QA_SHA: $p"
done
ok "كل ملفات القائمة موجودة عند QA_SHA (${#EXTRA[@]} ملفًا)"
if [ "$APPLY" -eq 1 ]; then
  for p in "${EXTRA[@]}"; do git checkout "$QA_SHA" -- "$p"; done
  ok "نُقلت ${#EXTRA[@]} وثيقة/ملف دليل"
else
  warn "معاينة: كان سيُنقل ${#EXTRA[@]} ملفًا"
fi

say "5ب/7 نسخ حزمة التجهيز نفسها إلى الفرع (توثيق الدمج)"
if [ "$APPLY" -eq 1 ]; then
  mkdir -p merge-prep
  cp "$PREP/README.md" "$PREP/MERGE_REPORT.md" "$PREP/PR_BODY.md" \
     "$PREP/files.tsv" "$PREP/extra-files.txt" \
     "$PREP/make_clean_branch.sh" "$PREP/verify.sh" merge-prep/
  chmod +x merge-prep/make_clean_branch.sh merge-prep/verify.sh
  git add -A merge-prep
  ok "نُسخت 7 ملفات من حزمة merge-prep (وأُضيفت للفهرسة)"
else
  warn "معاينة: كانت ستُنسخ حزمة merge-prep (7 ملفات)"
fi

# ------------------------------------------------------ 6) تحقّق نهائي
say "6/7 تحقّق نهائي"
if [ "$APPLY" -eq 1 ]; then
  # لا شيء من المستبعدات دخل
  for bad in "qa/runs/" "qa/trigger/" "docs/backup/"; do
    if git ls-files --error-unmatch -- ":(glob)${bad}*" >/dev/null 2>&1; then
      die "دخل ملف مستبعد: $bad — ألغِ الفرع وراجع files.tsv"
    fi
  done
  ok "لا qa/runs ولا qa/trigger ولا docs/backup في الفرع"

  git show "HEAD:version.json" | diff -q - <(git show "$BASE:version.json") >/dev/null \
    || die "version.json تغيّر بعد النقل"
  ok "version.json لم يتغيّر"

  grep -q 'kUpdatesEnabled = false' lib/services/update_service.dart || die "kUpdatesEnabled تغيّر"
  grep -q 'static bool enabled = false;' lib/services/sync/sync_engine.dart || die "SyncFlags تغيّر"
  python3 tool/release_guard.py >/dev/null || die "Release guard يفشل بعد النقل"
  ok "الحرّاس الثلاثة سليمة بعد النقل"

  CHANGED=$(git diff --cached --name-status "$BASE" | wc -l)
  printf '  عدد التغييرات المرحّلة عن الأساس: %s\n' "$CHANGED"

  git commit -q -m "merge-prep: كود التطبيق المختبَر $CODE_SHA (lib + test + android_custom + CI + tool) بلا qa/runs أو أدلة خام

الكود المصدري مطابق بايت-ببايت لـ $CODE_SHA الذي بُني منه APK
sha256=66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416
وشُغّل عليه: analyze + 285 اختبارًا + Release Guard (run 46708489470).

مستبعد: qa/runs (142 ملفًا) · qa/trigger · docs/backup (نسخ تحتوي مواد حسّاسة).
مضمّن: 9 تقارير QA + ملخصات/لقطات مرجعية (41 ملفًا) لـ 10 حزم أدلة.

بلا دمج، بلا نشر، بلا تغيير version.json، بلا تفعيل تحديثات أو مزامنة."
  ok "التزام واحد أُنشئ: $(git rev-parse --short HEAD)"
  printf '  إحصاء: '; git show --stat --oneline HEAD | tail -1
else
  warn "معاينة: لم يُغيَّر شيء. نفّذ بـ --apply لإنشاء الفرع فعليًا."
fi

# ---------------------------------------------------- 7) الخطوات التالية
say "7/7 الخطوات التالية (لا تُنفَّذ تلقائيًا)"
cat <<EOF
  1) مراجعة الفرع محليًا:
       git log --oneline $BASE..$NEW_BRANCH | head
       git diff --stat $BASE..$NEW_BRANCH | tail -1
  2) دفع الفرع (إن أردت):            bash merge-prep/make_clean_branch.sh --apply --push
  3) فتح Draft PR بعد الدفع:          gh pr create --draft --base main \\
        --head $NEW_BRANCH --title "merge-prep: كود 05e4dae المختبَر" \\
        --body-file merge-prep/PR_BODY.md
  4) CI سيشغّل تلقائيًا على الـPR: flutter analyze · 285 اختبارًا · Release guard
  5) لا دمج ولا نشر قبل موافقة صريحة مكتوبة.
EOF
if [ "$PUSH" -eq 1 ]; then
  [ "$APPLY" -eq 1 ] || die "--push يحتاج --apply"
  say "دفع الفرع"
  git push -u origin "$NEW_BRANCH"
  ok "دُفع $NEW_BRANCH (لا دمج، لا نشر)"
fi
if [ "$PR" -eq 1 ]; then
  [ "$PUSH" -eq 1 ] || die "--pr يحتاج --push"
  say "فتح Draft PR"
  gh pr create --draft --base main --head "$NEW_BRANCH" \
    --title "merge-prep: كود Azkari المختبَر 05e4dae (Draft — للمراجعة فقط)" \
    --body-file merge-prep/PR_BODY.md
fi
say "انتهى — لا دمج ولا نشر."
