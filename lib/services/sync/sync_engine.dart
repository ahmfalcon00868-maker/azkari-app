import 'package:shared_preferences/shared_preferences.dart';

import 'sync_doc.dart';
import 'sync_pending.dart';
import 'sync_remote.dart';

/// مفتاح تشغيل المزامنة. يبقى `false` حتى بوابة التحقق النهائية.
class SyncFlags {
  SyncFlags._();

  /// لا تُشغَّل أي دورة مزامنة تلقائية عندما تكون `false`.
  static bool enabled = false;
}

/// نتيجة دورة مزامنة — بلا أي بيانات مستخدم (آمنة للتشخيص والواجهة).
enum SyncOutcomeKind {
  /// لا جلسة ⇒ لا شبكة ولا لمس بيانات.
  needsAuth,

  /// لا شيء للرفع، والنسخة البعيدة محدَّثة.
  upToDate,

  /// رُفعت نسخة وأُكِّدت بالقراءة.
  pushed,

  /// فشل شبكة/مهلة/5xx — تُعاد المحاولة لاحقًا، والبيانات لم تُمسّ.
  offline,

  /// 401/403 من البوابة أو RLS.
  forbidden,

  /// المستند يتجاوز 256 KiB ⇒ رفض كامل بلا اقتطاع.
  tooLarge,

  /// استمر التعارض بعد كل الجولات.
  conflict,

  /// خطأ غير مصنَّف.
  error,
}

class SyncOutcome {
  const SyncOutcome(this.kind, {this.rounds = 0, this.detail = ''});

  final SyncOutcomeKind kind;
  final int rounds;
  final String detail;

  bool get ok =>
      kind == SyncOutcomeKind.upToDate || kind == SyncOutcomeKind.pushed;

  @override
  String toString() =>
      'SyncOutcome(${kind.name}, rounds=$rounds${detail.isEmpty ? '' : ', $detail'})';
}

/// محرّك الدورة: pull → merge → apply → push(CAS) → read-back.
///
/// قواعد ثابتة (لا تُخترق):
/// 1. لا رفع قبل جلسة.
/// 2. كل رفع يُبنى على نسخة سُحبت في نفس الجولة (merge قبل push).
/// 3. الكتابة شرطية بـ`rev` — والرمز لا يأتي من الساعة أبدًا.
/// 4. لا `markPushed` إلا بعد أن تحتوي القراءة اللاحقة كل ما رُفع.
/// 5. لا اقتطاع: تجاوز 256 KiB = رفض الدورة كاملة.
class SyncEngine {
  SyncEngine({
    required this.prefs,
    required this.remote,
    required this.resolveUid,
    this.maxRounds = 3,
    bool Function()? enabled,
  }) : _enabled = enabled ?? (() => SyncFlags.enabled);

  final SharedPreferences prefs;
  final SyncRemote remote;

  /// يُرجع `uid` صاحب الجلسة، أو `null` إن لم تكن هناك جلسة صالحة.
  final Future<String?> Function() resolveUid;

  final int maxRounds;

  /// حاجز التعطيل: يُفحص **داخل المحرك** لا في المُشغِّلات فقط، فلا يمكن
  /// لأي استدعاء مباشر (أو مسار مستقبلي) أن يتصل بالشبكة والمفتاح مغلق.
  /// الاختبارات تمرّر `() => true` صراحةً.
  final bool Function() _enabled;

  int _inFlight = 0;

  /// `single-flight`: دورة واحدة في كل مرة (بلا طابور ولا تكرار).
  Future<SyncOutcome> syncNow() async {
    if (_inFlight > 0) return const SyncOutcome(SyncOutcomeKind.upToDate);
    _inFlight++;
    try {
      return await _run();
    } finally {
      _inFlight--;
    }
  }

  Future<SyncOutcome> _run() async {
    if (!_enabled()) {
      // لا جلسة تُطلب، ولا سحب ولا دفع: خروج قبل أي لمسة شبكة أو بيانات.
      return const SyncOutcome(SyncOutcomeKind.needsAuth, detail: 'disabled');
    }
    String? uid;
    try {
      uid = await resolveUid();
    } catch (error) {
      return SyncOutcome(SyncOutcomeKind.needsAuth, detail: '$error');
    }
    if (uid == null || uid.isEmpty) {
      return const SyncOutcome(SyncOutcomeKind.needsAuth);
    }

    int rounds = 0;
    while (rounds < maxRounds) {
      rounds++;

      final SyncDoc local = await SyncStore.capture(prefs);

      RemoteRow? row;
      try {
        row = await remote.pull(uid);
      } on SyncRemoteException catch (error) {
        return SyncOutcome(_kindOf(error.status), rounds: rounds, detail: error.detail);
      }

      final SyncDoc remoteDoc = row == null
          ? SyncDoc.empty(local.device)
          : SyncDoc.fromJson(row.json, device: local.device);

      final SyncDoc merged = local.merge(remoteDoc)..device = local.device;
      merged.updated = DateTime.now().millisecondsSinceEpoch;
      await SyncStore.saveMeta(prefs, merged);
      // `expected: local` ⇒ أي تعديل جرى أثناء الدورة لا يُكتب فوقه.
      await SyncStore.apply(prefs, merged, expected: local);

      final SyncDoc upload = await SyncStore.capture(prefs);

      if (row != null && SyncPending.sameContent(upload, remoteDoc)) {
        // لا جديد يُرفع، والبعيد يحتوي كل شيء.
        await SyncStore.markPushed(prefs, upload);
        return SyncOutcome(SyncOutcomeKind.upToDate, rounds: rounds);
      }

      if (_isEmpty(upload) && row == null) {
        return SyncOutcome(SyncOutcomeKind.upToDate, rounds: rounds);
      }

      final Map<String, dynamic> body = upload.toJson();
      if (!withinPayloadLimit(body)) {
        // رفض كامل: لا كتابة ولا اقتطاع ولا مسح للمعلّق.
        return SyncOutcome(SyncOutcomeKind.tooLarge, rounds: rounds);
      }

      final PushStatus status = row == null
          ? await remote.insertDoc(uid, body)
          : await remote.casUpdate(uid, body, row.rev);

      if (status == PushStatus.conflict) {
        // سبقنا كاتب: نعيد الدورة من السحب والدمج.
        continue;
      }
      if (status != PushStatus.ok) {
        return SyncOutcome(_kindOf(status), rounds: rounds);
      }

      // قراءة تحقّق: النجاح لا يُعلن قبل أن تُقرأ النسخة وتحتوي المرفوع.
      RemoteRow? back;
      try {
        back = await remote.pull(uid);
      } on SyncRemoteException catch (error) {
        return SyncOutcome(_kindOf(error.status), rounds: rounds, detail: error.detail);
      }
      if (back == null) continue;

      final SyncDoc readBack = SyncDoc.fromJson(back.json, device: upload.device);
      if (!SyncPending.remoteContains(upload, readBack)) {
        // استُبدل الصف بعد رفعنا ⇒ لا نجاح، نعيد الدورة.
        continue;
      }

      await SyncStore.markPushed(prefs, upload);
      return SyncOutcome(SyncOutcomeKind.pushed, rounds: rounds);
    }

    return SyncOutcome(SyncOutcomeKind.conflict, rounds: rounds);
  }

  static bool _isEmpty(SyncDoc doc) =>
      doc.counters.isEmpty && doc.items.isEmpty && doc.values.isEmpty;

  static SyncOutcomeKind _kindOf(PushStatus status) {
    switch (status) {
      case PushStatus.offline:
        return SyncOutcomeKind.offline;
      case PushStatus.needsAuth:
        return SyncOutcomeKind.needsAuth;
      case PushStatus.forbidden:
        return SyncOutcomeKind.forbidden;
      case PushStatus.tooLarge:
        return SyncOutcomeKind.tooLarge;
      case PushStatus.conflict:
        return SyncOutcomeKind.conflict;
      case PushStatus.error:
        return SyncOutcomeKind.error;
      case PushStatus.ok:
        return SyncOutcomeKind.pushed;
    }
  }
}
