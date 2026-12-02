import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_engine.dart';
import 'package:azkari/services/sync/sync_remote.dart';

/// حالة جهاز كامل (كل مفاتيح تخزينه المحلي) — لتمثيل أجهزة متعددة بالتتابع،
/// لأن `SharedPreferences.setMockInitialValues` تستبدل المخزن المشترك.
typedef DeviceState = Map<String, Object?>;

const String kTestUid = '11111111-1111-1111-1111-111111111111';
const String kOtherUid = '22222222-2222-2222-2222-222222222222';

Map<String, dynamic> deepCopy(Map<String, dynamic> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

/// ينشئ جهازًا بمخزون محلي معطى.
Future<SharedPreferences> device(DeviceState values) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    for (final MapEntry<String, Object?> entry in values.entries)
      if (entry.value != null) entry.key: entry.value!,
  });
  return SharedPreferences.getInstance();
}

/// ينفّذ [body] على جهاز بحالته، ثم يعيد حالته بعد التغيير.
Future<DeviceState> withDevice(
  DeviceState state,
  Future<void> Function(SharedPreferences prefs) body,
) async {
  final SharedPreferences prefs = await device(state);
  await body(prefs);
  return <String, Object?>{
    for (final String key in prefs.getKeys()) key: prefs.get(key),
  };
}

SyncEngine engineFor(
  SharedPreferences prefs,
  SyncRemote remote, {
  String? uid = kTestUid,
  int maxRounds = 3,
}) =>
    SyncEngine(
      prefs: prefs,
      remote: remote,
      resolveUid: () async => uid,
      maxRounds: maxRounds,
      // الاختبارات تشغّل المحرك صراحةً؛ الحاجز الحقيقي يُختبر مستقلًا.
      enabled: () => true,
    );

/// نتيجة تشغيل جهاز: حالته الجديدة + نتيجة الدورة.
class SyncRun {
  const SyncRun(this.state, this.outcome);

  final DeviceState state;
  final SyncOutcome outcome;
}

/// ينفّذ دورة مزامنة واحدة على جهاز بحالته ويعيد الحالة + النتيجة.
Future<SyncRun> syncState(
  DeviceState state,
  SyncRemote remote, {
  Future<void> Function(SharedPreferences prefs)? prepare,
  int maxRounds = 3,
}) async {
  late SyncOutcome outcome;
  final DeviceState next = await withDevice(state, (SharedPreferences prefs) async {
    await prepare?.call(prefs);
    outcome = await engineFor(prefs, remote, maxRounds: maxRounds).syncNow();
  });
  return SyncRun(next, outcome);
}

/// خادم في الذاكرة: صف واحد لكل مستخدم + `rev` + محاكاة قفل الصف.
///
/// `casUpdate` يحاكي `READ COMMITTED`: الشرط يُقيَّم على النسخة الحالية بعد
/// أي كتابة سبقت ⇒ صفر صفوف عند تغيّر `rev`، وهي «تعارض» لا «نجاح».
class FakeSyncServer implements SyncRemote {
  Map<String, dynamic>? payload;
  int rev = 0;
  String? updatedAt;

  int pullCalls = 0;
  int insertCalls = 0;
  int updateCalls = 0;
  int conflicts = 0;

  /// فشل سحب مصطنع (شبكة/مصادقة/RLS).
  PushStatus? forcedPullError;

  /// فشل سحب لاستدعاء **واحد** محدد (1-based) ثم يعود طبيعيًا.
  int? failPullAtCall;
  PushStatus failPullStatus = PushStatus.offline;

  /// فشل دفع لعدد محدد من المحاولات ثم يعود طبيعيًا.
  int failPushTimes = 0;
  PushStatus failPushStatus = PushStatus.offline;

  /// كاتب آخر يسبقنا بين السحب والكتابة (اختبار التعارض الحقيقي).
  Map<String, dynamic>? Function()? injectBeforeUpdate;
  bool _injected = false;

  /// تعديل بعد الكتابة الناجحة وقبل قراءة التحقق (استبدال مباغت).
  void Function(FakeSyncServer server)? afterWrite;
  bool _afterWriteFired = false;

  /// يجعل المكتوب ناقصًا مساهمة (لاختبار عدم مسح «المعلّق»).
  bool dropContributionOnWrite = false;

  bool get isEmpty => payload == null;

  /// يحمّل مستندًا كصف حالي.
  void seedDoc(SyncDoc doc, {int? atRev}) {
    payload = deepCopy(doc.toJson());
    rev = atRev ?? (rev == 0 ? 1 : rev + 1);
  }

  SyncDoc doc({String device = 'reader'}) =>
      SyncDoc.fromJson(deepCopy(payload ?? <String, dynamic>{}), device: device);

  @override
  Future<RemoteRow?> pull(String uid) async {
    pullCalls++;
    if (forcedPullError != null) throw SyncRemoteException(forcedPullError!);
    if (failPullAtCall == pullCalls) {
      throw SyncRemoteException(failPullStatus, 'simulated');
    }
    final Map<String, dynamic>? current = payload;
    if (current == null) return null;
    return RemoteRow(json: deepCopy(current), rev: rev);
  }

  @override
  Future<PushStatus> insertDoc(String uid, Map<String, dynamic> doc) async {
    insertCalls++;
    if (failPushTimes > 0) {
      failPushTimes--;
      return failPushStatus;
    }
    if (payload != null) return PushStatus.conflict;
    _write(doc);
    rev = 1;
    updatedAt = 'rev:1';
    _fireAfterWrite();
    return PushStatus.ok;
  }

  @override
  Future<PushStatus> casUpdate(
      String uid, Map<String, dynamic> doc, int expectedRev) async {
    updateCalls++;
    if (failPushTimes > 0) {
      failPushTimes--;
      return failPushStatus;
    }
    final Map<String, dynamic>? Function()? inject = injectBeforeUpdate;
    if (inject != null && !_injected) {
      _injected = true;
      // كاتب آخر سبقنا: يكتب ويعيد `rev` إلى expectedRev + 1.
      final Map<String, dynamic>? injected = inject();
      if (injected != null) payload = deepCopy(injected);
      rev = expectedRev + 1;
      updatedAt = 'rev:${expectedRev + 1}';
    }
    if (payload == null) return PushStatus.conflict;
    if (rev != expectedRev) {
      conflicts++;
      return PushStatus.conflict;
    }
    _write(doc);
    rev = expectedRev + 1;
    updatedAt = 'rev:$rev';
    _fireAfterWrite();
    return PushStatus.ok;
  }

  void _write(Map<String, dynamic> doc) {
    final Map<String, dynamic> stored = deepCopy(doc);
    if (dropContributionOnWrite) {
      final Object? counters = stored['counters'];
      if (counters is Map && counters.isNotEmpty) {
        counters.remove(_firstCounterKey(counters));
      }
    }
    payload = stored;
  }

  void _fireAfterWrite() {
    if (afterWrite != null && !_afterWriteFired) {
      _afterWriteFired = true;
      afterWrite!(this);
    }
  }

  static String _firstCounterKey(Map<dynamic, dynamic> counters) =>
      counters.keys.first.toString();
}
