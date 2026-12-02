import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/sync/sync_remote.dart';

/// خادم مصغّر يطبّق **نمط `rev`** (المعتمد في S4):
/// الكتابة تنجح فقط إن كان `rev` الحالي = المتوقع، وتزيده بواحد.
class _RevCas {
  Map<String, dynamic>? payload = <String, dynamic>{'marker': 'X'};
  int rev = 1;

  PushStatus write(Map<String, dynamic> doc, int expectedRev) {
    if (rev != expectedRev) return PushStatus.conflict;
    payload = doc;
    rev = rev + 1;
    return PushStatus.ok;
  }
}

/// خادم مصغّر يطبّق **نمط `updated_at`** (المرفوض):
/// الشرط على الطابع الزمني، والقيمة الجديدة يرسلها العميل — فقد تتساوى.
class _TimestampCas {
  Map<String, dynamic>? payload = <String, dynamic>{'marker': 'X'};
  String ts = 'N';

  PushStatus write(
      Map<String, dynamic> doc, String expectedTs, String newTs) {
    if (ts != expectedTs) return PushStatus.conflict;
    payload = doc;
    ts = newTs;
    return PushStatus.ok;
  }
}

/// T23/T24: إثبات القرار — `rev` يمنع الكتابة المبنية على نسخة قديمة،
/// و`updated_at` وحده لا يمنعها. هذه الاختبارات **توثّق** سبب اعتماد `rev`.
void main() {
  group('إثبات CAS', () {
    test('T23: كتابتان من الأساس نفسه لا تنجحان معًا — حتى مع تساوي الطابع',
        () {
      final _RevCas server = _RevCas();
      const Map<String, dynamic> a = <String, dynamic>{'marker': 'A'};
      const Map<String, dynamic> b = <String, dynamic>{'marker': 'B'};

      // كلاهما مبني على rev = 1، وكلاهما ينتج نفس الطابع الزمني «T» ضمنًا.
      final PushStatus first = server.write(a, 1);
      final PushStatus second = server.write(b, 1);

      expect(first, PushStatus.ok, reason: 'الكاتب الأول ينجح');
      expect(second, PushStatus.conflict,
          reason: 'الثاني يُرفض لأن rev تغيّر — لا يعتمد على الوقت');
      expect(server.payload!['marker'], 'A');
      expect(server.rev, 2);
    });

    test('T24: ABA — updated_at يقبل كتابة قديمة، rev يرفضها', () {
      // ── نمط updated_at: B كتب بمحتوى Y بنفس القيمة N، ثم C (قرأ X عند N)
      //    يمرّر شرطًا على N فينجح ⇒ محتوى Y يُمحى بصمت.
      final _TimestampCas ts = _TimestampCas();
      expect(ts.write(<String, dynamic>{'marker': 'Y'}, 'N', 'N'), PushStatus.ok);
      expect(ts.write(<String, dynamic>{'marker': 'Z'}, 'N', 'N2'), PushStatus.ok,
          reason: 'الثغرة: الرمز N يشير إلى محتويين');
      expect(ts.payload!['marker'], 'Z', reason: 'Y مفقود — كتابة قديمة نجحت');

      // ── نمط rev: نفس التسلسل يُرفض في الطرف الثاني.
      final _RevCas rev = _RevCas();
      expect(rev.write(<String, dynamic>{'marker': 'Y'}, 1), PushStatus.ok);
      expect(rev.write(<String, dynamic>{'marker': 'Z'}, 1), PushStatus.conflict,
          reason: 'rev صار 2، فلا يمكن أن ينجح من قرأ 1');
      expect(rev.payload!['marker'], 'Y', reason: 'لا فقد');
    });
  });
}
