import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس عطل «Unable to start receiver ...WidgetProvider» على أندرويد 14+.
///
/// السبب المُثبت بـ Stack Trace من جهاز أندرويد 16:
/// `home_widget 0.6.0` تُنشئ `ActivityOptions` بخيار
/// `pendingIntentBackgroundActivityStartMode` وتُمرّره إلى
/// `PendingIntent.getActivity`، فيرفضه النظام:
/// `IllegalArgumentException: pendingIntentBackgroundActivityStartMode must not
/// be set when creating a PendingIntent` — فيموت التطبيق داخل `onReceive`.
///
/// هذه الاختبارات تمنع رجوع الاستدعاء المسبب للعطل إلى أي ويدجت.
void main() {
  late String ayah;
  late String tasbih;
  late String helper;

  /// يُزيل أسطر التعليقات: التعليقات تشرح العلّة وتذكر أسماء الواجهات الممنوعة.
  String codeOnly(String source) => source
      .split('\n')
      .where((line) {
        final t = line.trimLeft();
        return !t.startsWith('//') && !t.startsWith('*') && !t.startsWith('/*');
      })
      .join('\n');

  late String ayahCode;
  late String tasbihCode;
  late String helperCode;

  setUpAll(() {
    ayah = File('android_custom/app/src/main/kotlin/com/flc/azkari/AyahWidgetProvider.kt')
        .readAsStringSync();
    tasbih = File('android_custom/app/src/main/kotlin/com/flc/azkari/TasbihWidgetProvider.kt')
        .readAsStringSync();
    helper = File('android_custom/app/src/main/kotlin/com/flc/azkari/WidgetLaunchIntents.kt')
        .readAsStringSync();
    ayahCode = codeOnly(ayah);
    tasbihCode = codeOnly(tasbih);
    helperCode = codeOnly(helper);
  });

  test('لا استدعاء لـ HomeWidgetLaunchIntent.getActivity في أي ويدجت', () {
    expect(ayahCode.contains('HomeWidgetLaunchIntent.getActivity('), isFalse);
    expect(tasbihCode.contains('HomeWidgetLaunchIntent.getActivity('), isFalse);
    expect(ayahCode.contains('HomeWidgetLaunchIntent'), isFalse,
        reason: 'لا يبقى أي استخدام لواجهة المكتبة المعطوبة في ويدجت الآية');
  });

  test('لا ضبط pendingIntentBackgroundActivityStartMode عند إنشاء PendingIntent', () {
    expect(helperCode.contains('pendingIntentBackgroundActivityStartMode'), isFalse,
        reason: 'الخيار خاص بالإرسال لا بالإنشاء — ضبطه يُسقط المستقبل');
    expect(helperCode.contains('ActivityOptions'), isFalse);
  });

  test('كلا الويدجتين يفتحان التطبيق بالمسار الصحيح عبر البديل الآمن', () {
    expect(ayah.contains('WidgetLaunchIntents.openApp(context, "azkari://azkar"'),
        isTrue);
    expect(tasbih.contains('WidgetLaunchIntents.openApp(context, "azkari://tasbih"'),
        isTrue);
  });

  test('البديل يحافظ على عقد home_widget مع Dart', () {
    // الإجراء والبيانات هما ما يتعرّف عليهما initiallyLaunchedFromHomeWidget.
    expect(helperCode.contains('HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION'), isTrue);
    expect(helperCode.contains('PendingIntent.FLAG_IMMUTABLE'), isTrue);
    expect(helperCode.contains('Uri.parse(uri)'), isTrue);
  });

  test('ونتائج الأبقار والأذكار لم تُمسّ: الويدجت ما زالت ترسم عناصرها', () {
    expect(ayah.contains('R.layout.widget_ayah'), isTrue);
    expect(ayah.contains('setTextViewText(R.id.widget_ayah_text'), isTrue);
    expect(tasbih.contains('R.layout.widget_tasbih'), isTrue);
    expect(tasbih.contains('ACTION_INC'), isTrue);
  });
}
