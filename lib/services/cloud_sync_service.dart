import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'sync/sync_doc.dart';
import 'sync/sync_keys.dart';

/// Free Cloud Sync & Local JSON Backup Service for Azkari.
///
/// [kSupabaseProjectUrl] must be the **project base URL only**
/// (e.g. `https://project-ref.supabase.co`) — never a full function/REST URL,
/// because every endpoint below is built by appending its own path. A URL with
/// a path makes every request hit the wrong place (404), which is why
/// [isCloudConfigured] rejects it.
class CloudSyncService {
  CloudSyncService._();
  static final CloudSyncService instance = CloudSyncService._();

  static const String kSupabaseProjectUrl =
      'https://knwtqvzwojywtascbeil.supabase.co';

  /// Base project URL (kept for existing call sites).
  static const String kSupabaseUrl = kSupabaseProjectUrl;

  /// Publishable client key. Safe to ship in the app; RLS protects the data.
  static const String kSupabaseAnonKey =
      'sb_publishable_COpqQQHx_d5P4TxnCTbO-w_dB2O-5gZ';

  /// `apikey`-only headers.
  ///
  /// Supabase's publishable keys (`sb_publishable_…`) are NOT JWTs, so they must
  /// never be sent as `Authorization: Bearer …` — the gateway then tries to
  /// verify them as a JWT and answers 401 "Invalid JWT". Only legacy `eyJ…`
  /// keys may be used in the Authorization header, and those are handled below.
  static Map<String, String> get authHeaders {
    final key = kSupabaseAnonKey.trim();
    final headers = <String, String>{'apikey': key};
    if (key.startsWith('eyJ')) {
      headers['Authorization'] = 'Bearer $key';
    }
    return headers;
  }

  static Map<String, String> get jsonAuthHeaders =>
      {...authHeaders, 'Content-Type': 'application/json'};

  static String get _base {
    var url = kSupabaseProjectUrl.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  /// PostgREST base: `<project>/rest/v1`
  static String get restUrl => '$_base/rest/v1';

  /// Edge Functions base: `<project>/functions/v1`
  static String get functionsUrl => '$_base/functions/v1';

  /// Builds a PostgREST URL, e.g. [rest] `azkari_sync?select=payload`.
  static String rest(String pathAndQuery) => '$restUrl/$pathAndQuery';

  /// Builds an Edge Function URL, e.g. [function] `verify-bybit`.
  static String function(String name) => '$functionsUrl/$name';

  static bool get isCloudConfigured {
    final url = kSupabaseProjectUrl.trim();
    if (!url.startsWith('https://') || !url.contains('.supabase.co')) {
      return false;
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      return false;
    }
    return kSupabaseAnonKey.trim().length > 20;
  }

  /// Human readable hint for the HTTP failures that are actually actionable.
  static String describeHttpFailure(int statusCode) {
    switch (statusCode) {
      case 401:
        return 'انتهت أو رُفضت صلاحية الاتصال بالسحابة (401). تأكد من صحة مفتاح Supabase وأنه في ترويسة apikey فقط.';
      case 403:
        return 'السحابة رفضت العملية (403). راجع سياسات RLS للجداول في Supabase.';
      case 404:
        return 'المسار أو الجدول غير موجود على السحابة (404). تأكد من إنشاء الجداول في Supabase.';
      default:
        return 'فشل الاتصال بالسحابة (HTTP $statusCode).';
    }
  }

  /// مفتاح الصيغة الجديدة (schema 2) — انظر `SyncDoc`.
  static const String kSnapshotSchemaV2 = 'azkari_sync_v2';
  static const String kSnapshotSchemaV1 = 'azkari_sync_v1';

  /// يبني مستند v2 من الحالة المحلية (عدّادات + عناصر + قيم).
  ///
  /// يستخدم القائمة البيضاء الفعلية في [SyncKeys] وحدها، ولا يمسّ الدفع/PRO
  /// ولا تفضيلات الجهاز.
  Future<Map<String, dynamic>> exportSnapshot(SharedPreferences prefs) async {
    final SyncDoc doc = await SyncStore.capture(prefs);
    return <String, dynamic>{
      'schema': kSnapshotSchemaV2,
      'doc': doc.toJson(),
      // نسخة كاملة لبقية التفضيلات المحلية (بلا مفاتيح محظورة) حتى يبقى
      // زر «نسخ ملف النسخة الاحتياطية» يغطي ما كان يغطيه سابقًا.
      'prefs': _localPrefsSnapshot(prefs),
    };
  }

  /// كل التفضيلات المحلية من نوع بسيط، عدا المفاتيح المحظورة.
  Map<String, dynamic> _localPrefsSnapshot(SharedPreferences prefs) {
    final out = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      if (SyncKeys.isForbidden(key)) continue;
      if (key == SyncKeys.metaKey || key == SyncStore.pushedHashKey) continue;
      final value = prefs.get(key);
      if (value is int || value is bool || value is double || value is String) {
        out[key] = value;
      } else if (value is List) {
        out[key] = value.map((e) => e.toString()).toList();
      }
    }
    return out;
  }

  Future<String> exportSnapshotJson(SharedPreferences prefs) async {
    final Map<String, dynamic> snapshot = await exportSnapshot(prefs);
    return const JsonEncoder.withIndent('  ').convert(snapshot);
  }

  /// يستورد نسخة JSON. يدعم صيغتين:
  ///
  /// - **v2** (الجديدة): دمج كامل بقواعد `SyncDoc` (لا يفقد شيئًا، ولا يطغى
  ///   الأقدم على الأحدث).
  /// - **v1** (نسخ قديمة/يدوية): تملأ فقط المفاتيح **غير الموجودة** محليًا،
  ///   ولا تستبدل أي قيمة موجودة — حماية للبيانات الأحدث على الجهاز.
  Future<ImportResult> importSnapshotJson(
      SharedPreferences prefs, String rawJson) async {
    Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      return ImportResult.failed('ملف غير صالح (JSON)');
    }
    if (decoded is! Map<String, dynamic>) {
      return ImportResult.failed('بنية غير معروفة');
    }

    // v2 — الصيغة الجديدة.
    final Object? schemaTag = decoded['schema'];
    final Object? docJson = decoded['doc'];
    if (docJson is Map<String, dynamic> ||
        (schemaTag is int && schemaTag == SyncDoc.schema) ||
        decoded.containsKey('counters')) {
      final Map<String, dynamic> payload =
          docJson is Map<String, dynamic> ? docJson : decoded;
      try {
        final SyncDoc remote = SyncDoc.fromJson(payload);
        final SyncDoc merged = await SyncStore.acceptRemote(prefs, remote);
        // بقية التفضيلات: تُملأ المفاتيح الناقصة فقط (لا نستبدل الأحدث).
        final Object? rest = decoded['prefs'];
        if (rest is Map) {
          await _fillMissing(prefs, rest.cast<String, dynamic>());
        }
        return ImportResult(
          ok: true,
          schema: kSnapshotSchemaV2,
          counters: merged.counters.length,
          items: merged.items.length,
          values: merged.values.length,
        );
      } catch (error) {
        return ImportResult.failed('تعذّر دمج المستند: $error');
      }
    }

    // v1 — نسخة قديمة: `{"data": {...}}` أو خريطة مسطّحة.
    final Object? data = decoded['data'];
    final Map<String, dynamic> flat = <String, dynamic>{};
    if (data is Map) {
      data.forEach((key, value) => flat[key.toString()] = value);
    } else {
      decoded.forEach((key, value) {
        if (key == 'schema' || key == 'exported_at' || key == 'data') return;
        flat[key] = value;
      });
    }

    final counts = await _fillMissing(prefs, flat);
    return ImportResult(
      ok: true,
      schema: kSnapshotSchemaV1,
      appliedKeys: counts.$1,
      skippedExisting: counts.$2,
      skippedForbidden: counts.$3,
    );
  }

  /// يملأ من [values] المفاتيح **غير الموجودة** فقط (محليًا)، ويتجاهل المحظورة.
  Future<(int, int, int)> _fillMissing(
      SharedPreferences prefs, Map<String, dynamic> values) async {
    int applied = 0;
    int skippedExisting = 0;
    int skippedForbidden = 0;
    for (final entry in values.entries) {
      final String key = entry.key;
      if (SyncKeys.isForbidden(key)) {
        skippedForbidden++;
        continue;
      }
      if (prefs.containsKey(key)) {
        // لا نستبدل قيمة موجودة (قد تكون أحدث من النسخة القديمة).
        skippedExisting++;
        continue;
      }
      final Object? value = entry.value;
      if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      } else if (value is List) {
        await prefs.setStringList(key, value.map((e) => e.toString()).toList());
      } else {
        continue;
      }
      applied++;
    }
    return (applied, skippedExisting, skippedForbidden);
  }

  Future<(bool, String)> pushToCloud(
      SharedPreferences prefs, String accountId) async {
    if (!isCloudConfigured) {
      await prefs.setString(
          'last_cloud_sync_at', DateTime.now().toIso8601String());
      return (
        false,
        'Cloud endpoint not configured yet (YOUR_SUPABASE_URL). Use JSON backup or add your Supabase keys.'
      );
    }
    try {
      final payload = {
        'user_id': accountId,
        'payload': await exportSnapshot(prefs),
        'updated_at': DateTime.now().toIso8601String(),
      };
      final res = await http
          .post(
            Uri.parse(rest('azkari_sync?on_conflict=user_id')),
            headers: {
              ...jsonAuthHeaders,
              'Prefer': 'resolution=merge-duplicates,return=minimal',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        await prefs.setString(
            'last_cloud_sync_at', DateTime.now().toIso8601String());
        return (true, 'Synced successfully');
      }
      return (false, describeHttpFailure(res.statusCode));
    } catch (e) {
      return (false, e.toString());
    }
  }

  Future<(bool, String)> pullFromCloud(
      SharedPreferences prefs, String accountId) async {
    if (!isCloudConfigured) {
      return (
        false,
        'Cloud endpoint not configured yet (YOUR_SUPABASE_URL).'
      );
    }
    try {
      final res = await http.get(
        Uri.parse(rest(
            'azkari_sync?user_id=eq.${Uri.encodeComponent(accountId)}&select=payload')),
        headers: authHeaders,
      ).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body);
        if (list is List && list.isNotEmpty && list.first['payload'] != null) {
          final result = await importSnapshotJson(
              prefs, jsonEncode(list.first['payload']));
          return (result.ok, result.ok ? 'Restored from cloud' : result.message);
        }
        return (false, 'No cloud backup found for this account');
      }
      return (false, describeHttpFailure(res.statusCode));
    } catch (e) {
      return (false, e.toString());
    }
  }
}
/// نتيجة استيراد نسخة JSON.
class ImportResult {
  ImportResult({
    this.ok = false,
    this.schema = '',
    this.message = '',
    this.counters = 0,
    this.items = 0,
    this.values = 0,
    this.appliedKeys = 0,
    this.skippedExisting = 0,
    this.skippedForbidden = 0,
  });

  ImportResult.failed(String message) : this(message: message);

  final bool ok;
  final String schema;
  final String message;

  /// إحصاءات صيغة v2.
  final int counters;
  final int items;
  final int values;

  /// إحصاءات صيغة v1.
  final int appliedKeys;
  final int skippedExisting;
  final int skippedForbidden;
}
