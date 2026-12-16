// =====================================================================
// نسخة مرجعية من Edge Function: verify-bybit (الإصدار 3 — ACTIVE)
// =====================================================================
// المصدر: استُخرجت من استجابة منصّة Supabase التي تُرجع حزمة ESZIP الخاصة
// بالوظيفة (الجزء النصي `source/index.ts`). لم أُنشئها ولم أُغيّرها.
//
// بيانات التحقّق (من واجهة الإدارة، لا من هذا الملف):
//   slug        : verify-bybit
//   version     : 3
//   status      : ACTIVE
//   verify_jwt  : false
//   ezbr_sha256 : 45f1904483d1295ba1671a6a4e184703c5977422392abbb9aeea16d50df484b2
//   secrets     : BYBIT_API_KEY, BYBIT_API_SECRET, SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY
//                 (القيم غير موجودة هنا ولا في أي ملف — تبقى في Supabase Secrets)
//
// ⚠️ التحذير: هذه نسخة **مرجعية للقراءة والمراجعة**، استُعيدت من الحزمة
//    المُجمَّعة. قبل إعادة النشر يجب مطابقتها مع الإصدار 3 في لوحة Supabase
//    (Edge Functions → verify-bybit → Version history) أو الاعتماد على نشر
//    الإصدار 3 نفسه من اللوحة. لا تُستخدم كبديل أعمى عن سجل الإصدارات.
// =====================================================================

// Supabase Edge Function: verify-bybit
// Deploy in Supabase Dashboard -> Edge Functions -> Create a new function -> Name: verify-bybit
// Add Secrets in Supabase Dashboard -> Edge Functions -> Secrets:
//   BYBIT_API_KEY    = <Your Read-Only Bybit API Key>
//   BYBIT_API_SECRET = <Your Read-Only Bybit API Secret>
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type"
};

async function hmacSha256Hex(secret, message) {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey("raw", enc.encode(secret), {
    name: "HMAC",
    hash: "SHA-256"
  }, false, ["sign"]);
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(message));
  return Array.from(new Uint8Array(sig)).map((b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  try {
    const { tx_id, plan, expected_amount, user_id } = await req.json();
    const cleanTxId = String(tx_id ?? "").trim();
    const planType = String(plan ?? "monthly"); // 'monthly' | 'yearly' | 'contribution'
    const minAmount = Number(expected_amount ?? (planType === "yearly" ? 16.7 : planType === "monthly" ? 1.99 : 1.0));

    if (!cleanTxId || cleanTxId.length < 6) {
      return new Response(JSON.stringify({ success: false, message: "Invalid Transfer ID" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" }
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const bybitKey = Deno.env.get("BYBIT_API_KEY") ?? "";
    const bybitSecret = Deno.env.get("BYBIT_API_SECRET") ?? "";
    if (!bybitKey || !bybitSecret) {
      return new Response(JSON.stringify({ success: false, message: "Bybit API secrets are not configured on server." }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" }
      });
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // 1. Ensure Transfer ID has never been redeemed before
    const { data: existing } = await supabase
      .from("bybit_verified_transfers")
      .select("tx_id")
      .eq("tx_id", cleanTxId)
      .maybeSingle();
    if (existing) {
      return new Response(JSON.stringify({ success: false, message: "This Transfer ID has already been used." }), {
        status: 409,
        headers: { ...corsHeaders, "Content-Type": "application/json" }
      });
    }

    // 2. Query Bybit V5 Internal Deposit Records (off-chain)
    const timestamp = Date.now().toString();
    const recvWindow = "10000";
    const queryString = `coin=USDT&txID=${encodeURIComponent(cleanTxId)}`;
    const preSign = `${timestamp}${bybitKey}${recvWindow}${queryString}`;
    const signature = await hmacSha256Hex(bybitSecret, preSign);
    const bybitRes = await fetch(`https://api.bybit.com/v5/asset/deposit/query-internal-record?${queryString}`, {
      method: "GET",
      headers: {
        "X-BAPI-API-KEY": bybitKey,
        "X-BAPI-TIMESTAMP": timestamp,
        "X-BAPI-RECV-WINDOW": recvWindow,
        "X-BAPI-SIGN": signature
      }
    });
    const bybitJson = await bybitRes.json();
    const rows = bybitJson?.result?.rows ?? [];
    if (bybitJson?.retCode !== 0 || !Array.isArray(rows) || rows.length === 0) {
      return new Response(JSON.stringify({
        success: false,
        message: "Transfer ID not found yet in Bybit internal deposits. Please double-check and try again in a few seconds."
      }), { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } });
    }

    const record = rows[0];
    const status = Number(record.status ?? 0); // 2 = Success
    const paidAmount = Number(record.amount ?? 0);
    if (status !== 2) {
      return new Response(JSON.stringify({
        success: false,
        message: "Transfer is still processing on Bybit. Try again shortly."
      }), { status: 202, headers: { ...corsHeaders, "Content-Type": "application/json" } });
    }

    // Allow tiny 0.05 USDT tolerance for rounding
    if (paidAmount + 0.05 < minAmount) {
      return new Response(JSON.stringify({
        success: false,
        message: `Received ${paidAmount} USDT, which is less than the required ${minAmount} USDT.`
      }), { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } });
    }

    // 3. Record verified Transfer ID in Supabase
    await supabase.from("bybit_verified_transfers").insert({
      tx_id: cleanTxId,
      plan: planType,
      amount: paidAmount,
      coin: "USDT",
      user_id: user_id ?? "anonymous"
    });

    const days = planType === "yearly" ? 365 : planType === "monthly" ? 30 : 0;
    return new Response(JSON.stringify({
      success: true,
      verified_amount: paidAmount,
      days,
      message: "Transfer verified successfully!"
    }), { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  } catch (err) {
    return new Response(JSON.stringify({ success: false, message: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" }
    });
  }
});
