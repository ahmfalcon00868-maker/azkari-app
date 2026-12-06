import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حماية من الانحدار للعطل الأخطر الذي أبلغ عنه المستخدم:
/// أزرار الصوت لم تكن تعمل إطلاقًا لأن **المانيفست المُبنى** كان يشير إلى
/// `com.ryanheise.audioservice.AudioServiceActivity` بدل نشاطنا المخصّص، فلم
/// تُسجَّل قناة `com.flc.azkari/volume` ولم يُستدعَ `dispatchKeyEvent`.
void main() {
  final workflow = File('.github/workflows/build_apk.yml').readAsStringSync();
  final activity = File(
          'android_custom/app/src/main/kotlin/com/flc/azkari/MainActivity.kt')
      .readAsStringSync();
  final policy = File(
          'android_custom/app/src/main/kotlin/com/flc/azkari/VolumeKeyPolicy.kt')
      .readAsStringSync();

  test('سكربت البناء يُشير إلى نشاطنا المخصّص في المانيفست', () {
    expect(workflow.contains('com.flc.azkari.MainActivity'), isTrue);
  });

  test('لا يُستخدم AudioServiceActivity كنشاط مُشغَّل مباشرة', () {
    expect(
      workflow.contains('audioservice.AudioServiceActivity'),
      isFalse,
      reason: 'الإشارة المباشرة تُلغي تسجيل قناة أزرار الصوت',
    );
  });

  test('النشاط المُشغَّل في APK يُتحقق منه آليًا في CI', () {
    expect(
      workflow.contains("grep -q 'com.flc.azkari.MainActivity' manifest.txt"),
      isTrue,
    );
  });

  test('MainActivity يرث AudioServiceActivity ويسجّل قناة الأزرار', () {
    expect(activity.contains('class MainActivity : AudioServiceActivity()'), isTrue);
    expect(activity.contains('com.flc.azkari/volume'), isTrue);
    expect(activity.contains('"volumeKey"'), isTrue);
  });

  test('النشاط يعرض تشخيصًا حيًا (capturing/presses)', () {
    expect(activity.contains('"diagnostics"'), isTrue);
    expect(activity.contains('"capturing"'), isTrue);
  });

  test('منطق الضغط موضوع في سياسة قابلة للاختبار على JVM', () {
    expect(policy.contains('object VolumeKeyPolicy'), isTrue);
    expect(policy.contains('MIN_PRESS_GAP_MS'), isTrue);
    expect(
      File('android_custom/app/src/test/kotlin/com/flc/azkari/VolumeKeyPolicyTest.kt')
          .existsSync(),
      isTrue,
    );
  });
}
