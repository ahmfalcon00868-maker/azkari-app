import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// سقف مستند المزامنة: 256 KiB على JSON المرمّز. التجاوز = رفض كامل، بلا اقتطاع.
const int kSyncMaxPayloadBytes = 256 * 1024;

/// الجدول الوحيد المستخدم في S4.
const String kSyncTable = 'azkari_sync';

/// هل المستند داخل السقف؟ (يساوي السقف مقبول، وأكبر منه مرفوض — بلا اقتطاع).
bool withinPayloadLimit(Map<String, dynamic> doc) =>
    utf8.encode(jsonEncode(doc)).length <= kSyncMaxPayloadBytes;

/// صف سحابي كما قُرئ (مستند + رمز الإصدار).
class RemoteRow {
  const RemoteRow({required this.json, required this.rev});

  /// حِمل المستند (`payload`) بلا أي تعديل.
  final Map<String, dynamic> json;

  /// رمز الإصدار `rev` — **الرمز الوحيد** المستخدم في CAS.
  final int rev;
}

/// نتيجة أي عملية شبكة على الصف.
enum PushStatus { ok, conflict, offline, needsAuth, forbidden, tooLarge, error }

/// خطأ قراءة يحمل تصنيفًا جاهزًا للمحرك.
class SyncRemoteException implements Exception {
  SyncRemoteException(this.status, [this.detail = '']);

  final PushStatus status;
  final String detail;

  @override
  String toString() => 'SyncRemoteException(${status.name}${detail.isEmpty ? '' : ': $detail'})';
}

/// منفذ رفيع فوق PostgREST. كل الطرق تعمل بجلسة المستخدم المستعادة من
/// `SecureSessionStore` (عبر عميل Supabase الوحيد في التطبيق) — لا مفتاح anon.
abstract class SyncRemote {
  /// الصف الحالي لصاحب الجلسة، أو `null` إن لم يوجد.
  Future<RemoteRow?> pull(String uid);

  /// إدراج أول (الصف غير موجود). يبدأ `rev = 1`.
  Future<PushStatus> insertDoc(String uid, Map<String, dynamic> doc);

  /// كتابة شرطية: تنجح فقط إن كان `rev` الحالي = [expectedRev]، وتكتب `rev + 1`.
  Future<PushStatus> casUpdate(
      String uid, Map<String, dynamic> doc, int expectedRev);
}

/// التنفيذ الحقيقي على عميل Supabase (الجلسة نفسها التي ضمنها S3).
class SupabaseSyncRemote implements SyncRemote {
  SupabaseSyncRemote({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<RemoteRow?> pull(String uid) async {
    try {
      final List<Map<String, dynamic>> rows = await _client
          .from(kSyncTable)
          .select('payload,rev')
          .eq('user_id', uid)
          .limit(1);
      if (rows.isEmpty) return null;
      final Map<String, dynamic> row = rows.first;
      final Object? payload = row['payload'];
      return RemoteRow(
        json: payload is Map
            ? payload.cast<String, dynamic>()
            : <String, dynamic>{},
        rev: (row['rev'] as num?)?.toInt() ?? 0,
      );
    } catch (error) {
      throw SyncRemoteException(_classify(error), '$error');
    }
  }

  @override
  Future<PushStatus> insertDoc(String uid, Map<String, dynamic> doc) async {
    try {
      await _client.from(kSyncTable).insert(<String, dynamic>{
        'user_id': uid,
        'payload': doc,
        // أول كتابة تبدأ من 1؛ والزيادة بعدها تحدث بـCAS فقط.
        'rev': 1,
        'updated_at': _nowIso(),
      });
      return PushStatus.ok;
    } catch (error) {
      return _classify(error);
    }
  }

  @override
  Future<PushStatus> casUpdate(
      String uid, Map<String, dynamic> doc, int expectedRev) async {
    try {
      final List<Map<String, dynamic>> rows =
          await _client.from(kSyncTable).update(<String, dynamic>{
        'payload': doc,
        'rev': expectedRev + 1,
        'updated_at': _nowIso(),
      }).eq('user_id', uid).eq('rev', expectedRev).select('rev');
      // 0 صفوف ⇒ سبقنا كاتب آخر بعد القراءة ⇒ تعارض، وليست نجاحًا.
      return rows.isEmpty ? PushStatus.conflict : PushStatus.ok;
    } catch (error) {
      return _classify(error);
    }
  }

  static String _nowIso() => DateTime.now().toUtc().toIso8601String();

  /// تصنيف الأخطاء: التعارض والإيقاع والمصادقة مُفصَّلة، والباقي «غير متصل»
  /// (آمن: يعيد المحاولة لاحقًا ولا يمسّ البيانات).
  static PushStatus _classify(Object error) {
    if (error is TimeoutException) return PushStatus.offline;
    if (error is http.ClientException) return PushStatus.offline;
    if (error is AuthException) return PushStatus.needsAuth;
    if (error is PostgrestException) {
      final String code = error.code ?? '';
      if (code == '23505') return PushStatus.conflict; // إدراج متزامن
      if (code == '42501') return PushStatus.forbidden; // RLS
      if (code == 'PGRST301' || code == 'PGRST302') {
        return PushStatus.needsAuth;
      }
      final String message = error.message.toLowerCase();
      if (message.contains('jwt') || message.contains('token')) {
        return PushStatus.needsAuth;
      }
      if (message.contains('permission') || message.contains('policy')) {
        return PushStatus.forbidden;
      }
    }
    return PushStatus.offline;
  }
}
