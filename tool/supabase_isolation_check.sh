#!/usr/bin/env bash
# =====================================================================
# اختبار عزل المستخدمين على مشروع Supabase الحقيقي (يُنفَّذ بعد تفعيل
# Anonymous Sign-In فقط). لا يحتاج أي سرّ: يستخدم المفتاح العام القابل للنشر
# الموجود أصلًا في التطبيق.
#
# الاستخدام:
#   bash tool/supabase_isolation_check.sh
#   (أو) SUPABASE_URL=... SUPABASE_PUBLISHABLE_KEY=... bash tool/supabase_isolation_check.sh
#
# ما يفعله:
#   1) ينشئ مستخدمَين مجهولَين (هويتان مستقلتان).
#   2) كل مستخدم يرفع صفًّا واحدًا في azkari_sync (payload فيه probe=true).
#   3) يتأكد أن كل مستخدم يرى صفه فقط، ولا يرى صف الآخر (قراءة).
#   4) يتأكد أن محاولة تعديل صف الآخر لا تُعدّل شيئًا (كتابة).
#   5) يطبع SQL لحذف صفوف الاختبار (لا يملك العميل صلاحية DELETE).
# =====================================================================
set -u

URL="${SUPABASE_URL:-https://knwtqvzwojywtascbeil.supabase.co}"
KEY="${SUPABASE_PUBLISHABLE_KEY:-sb_publishable_COpqQQHx_d5P4TxnCTbO-w_dB2O-5gZ}"

pass=0
fail=0
ok()   { echo "  PASS  $1"; pass=$((pass+1)); }
bad()  { echo "  FAIL  $1"; fail=$((fail+1)); }

jget() { python3 -c "import json,sys;d=json.load(sys.stdin);print(eval(sys.argv[1]))" "$1" 2>/dev/null; }

# 1) مستخدم مجهول جديد --------------------------------------------------
anon_signin() {
  curl -sS -X POST "$URL/auth/v1/signup" \
    -H "apikey: $KEY" -H "Content-Type: application/json" \
    -d '{"data":{},"gotrue_meta_security":{}}'
}

echo "== 1) إنشاء هويتين مجهولتين =="
A_JSON=$(anon_signin); B_JSON=$(anon_signin)
A_TOKEN=$(printf '%s' "$A_JSON" | jget "d.get('access_token','')")
B_TOKEN=$(printf '%s' "$B_JSON" | jget "d.get('access_token','')")

if [ -z "$A_TOKEN" ] || [ -z "$B_TOKEN" ]; then
  bad "تعذّر إنشاء مستخدم مجهول — تأكد أن Anonymous Sign-In مُفعّل في المشروع"
  printf 'استجابة الخادم: %s\n' "$(printf '%s' "$A_JSON" | cut -c1-300)"
  echo "النتيجة: $pass ناجح / $fail فاشل"
  exit 1
fi
ok "أُنشئ مستخدمان وحصلا على جلسة"

sub_of() {
  python3 - "$1" <<'PY'
import base64, json, sys
tok = sys.argv[1].split('.')[1]
tok += '=' * (-len(tok) % 4)
print(json.loads(base64.urlsafe_b64decode(tok))['sub'])
PY
}
A_SUB=$(sub_of "$A_TOKEN"); B_SUB=$(sub_of "$B_TOKEN")
echo "  A = $A_SUB"
echo "  B = $B_SUB"
[ "$A_SUB" != "$B_SUB" ] && ok "الهويتان مختلفتان" || bad "الهويتان متطابقتان (يجب أن تكونا مختلفتين)"

# 2) كل مستخدم يرفع صفه ------------------------------------------------
upsert() {
  curl -sS -o /dev/null -w '%{http_code}' -X POST "$URL/rest/v1/azkari_sync" \
    -H "apikey: $KEY" -H "Authorization: Bearer $1" \
    -H "Content-Type: application/json" \
    -H "Prefer: resolution=merge-duplicates,return=minimal" \
    -d "{\"user_id\":\"$2\",\"payload\":{\"probe\":true,\"tag\":\"$3\"}}"
}

echo "== 2) رفع صف لكل مستخدم =="
CODE_A=$(upsert "$A_TOKEN" "$A_SUB" "A")
CODE_B=$(upsert "$B_TOKEN" "$B_SUB" "B")
[ "$CODE_A" = "201" ] || [ "$CODE_A" = "204" ] && ok "المستخدم A رفع صفه (HTTP $CODE_A)" || bad "المستخدم A فشل في الرفع (HTTP $CODE_A)"
[ "$CODE_B" = "201" ] || [ "$CODE_B" = "204" ] && ok "المستخدم B رفع صفه (HTTP $CODE_B)" || bad "المستخدم B فشل في الرفع (HTTP $CODE_B)"

# 3) القراءة: يرى صفه فقط ----------------------------------------------
visible_count() {
  curl -sS "$URL/rest/v1/azkari_sync?select=user_id" \
    -H "apikey: $KEY" -H "Authorization: Bearer $1" \
    | python3 -c "import json,sys;print(len(json.load(sys.stdin)))"
}
other_count() {
  curl -sS "$URL/rest/v1/azkari_sync?select=user_id&user_id=eq.$2" \
    -H "apikey: $KEY" -H "Authorization: Bearer $1" \
    | python3 -c "import json,sys;print(len(json.load(sys.stdin)))"
}

echo "== 3) عزل القراءة =="
V_A=$(visible_count "$A_TOKEN"); O_A=$(other_count "$A_TOKEN" "$B_SUB")
V_B=$(visible_count "$B_TOKEN"); O_B=$(other_count "$B_TOKEN" "$A_SUB")
[ "$V_A" = "1" ] && ok "A يرى صفًّا واحدًا فقط (المتوقع 1)" || bad "A يرى $V_A صفًا (المتوقع 1)"
[ "$O_A" = "0" ] && ok "A لا يرى صف B" || bad "A يرى $O_A صفًّا من B"
[ "$V_B" = "1" ] && ok "B يرى صفًّا واحدًا فقط (المتوقع 1)" || bad "B يرى $V_B صفًا (المتوقع 1)"
[ "$O_B" = "0" ] && ok "B لا يرى صف A" || bad "B يرى $O_B صفًّا من A"

# 4) الكتابة: تعديل صف الآخر يجب ألا يغيّر شيئًا ------------------------
echo "== 4) عزل الكتابة =="
HTTP_PATCH=$(curl -sS -o /dev/null -w '%{http_code}' -X PATCH \
  "$URL/rest/v1/azkari_sync?user_id=eq.$B_SUB" \
  -H "apikey: $KEY" -H "Authorization: Bearer $A_TOKEN" \
  -H "Content-Type: application/json" \
  -H "Prefer: return=representation" \
  -d '{"payload":{"hijacked":true}}')
BODY_B=$(curl -sS "$URL/rest/v1/azkari_sync?select=payload&user_id=eq.$B_SUB" \
  -H "apikey: $KEY" -H "Authorization: Bearer $B_TOKEN")
if printf '%s' "$BODY_B" | grep -q hijacked; then
  bad "A تمكّن من تعديل صف B (HTTP $HTTP_PATCH)"
else
  ok "A لم يستطع تعديل صف B (HTTP $HTTP_PATCH، بيانات B سليمة)"
fi

# 5) محاولة انتحال الهوية عند الرفع ------------------------------------
echo "== 5) منع انتحال user_id عند الرفع =="
CODE_HIJACK=$(upsert "$A_TOKEN" "$B_SUB" "hijack")
if [ "$CODE_HIJACK" = "403" ] || [ "$CODE_HIJACK" = "401" ] || [ "$CODE_HIJACK" = "409" ]; then
  ok "رفض الخادم كتابة A باسم B (HTTP $CODE_HIJACK)"
else
  bad "الخادم قبِل كتابة A باسم B (HTTP $CODE_HIJACK)"
fi

echo
echo "النتيجة: $pass ناجح / $fail فاشل"
echo
echo "تنظيف صفوف الاختبار (يُنفَّذ من مالك المشروع — العميل لا يملك DELETE):"
echo "  delete from public.azkari_sync where payload->>'probe' = 'true';"
echo

[ "$fail" -eq 0 ] || exit 1
