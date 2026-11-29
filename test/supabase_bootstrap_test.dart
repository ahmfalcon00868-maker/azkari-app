import 'dart:async';
import 'dart:io';

import 'package:azkari/services/supabase_bootstrap.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SupabaseBootstrap — لا يعتمد على الشبكة ولا يحجب الإقلاع', () {
    test('البداية idle ولا يوجد أي جهد تهيئة قبل الاستدعاء', () {
      int calls = 0;
      final bootstrap = SupabaseBootstrap(initializer: () async => calls++);
      expect(bootstrap.status, SupabaseBootstrapStatus.idle);
      expect(bootstrap.isReady, isFalse);
      expect(calls, 0);
    });

    test('نجاح التهيئة ⇒ ready، والاستدعاء مرة واحدة فقط', () async {
      int calls = 0;
      final bootstrap = SupabaseBootstrap(initializer: () async {
        calls++;
      });

      await Future.wait(<Future<void>>[bootstrap.start(), bootstrap.start()]);

      expect(calls, 1, reason: 'start() المتكرر يجب ألا يهيّئ مرتين');
      expect(bootstrap.status, SupabaseBootstrapStatus.ready);
      expect(bootstrap.isReady, isTrue);
    });

    test('فشل الشبكة (SocketException) ⇒ failed بلا رمي استثناء', () async {
      final bootstrap = SupabaseBootstrap(
        initializer: () async => throw const SocketException('offline'),
      );

      await expectLater(bootstrap.start(), completes);

      expect(bootstrap.status, SupabaseBootstrapStatus.failed);
      expect(bootstrap.isReady, isFalse);
    });

    test('تهيئة معلّقة ⇒ timedOut بعد المهلة ولا تُعلّق التطبيق', () async {
      final never = Completer<void>();
      final bootstrap = SupabaseBootstrap(
        initializer: () => never.future,
        timeout: const Duration(milliseconds: 60),
      );

      final sw = Stopwatch()..start();
      await bootstrap.start();
      sw.stop();

      expect(bootstrap.status, SupabaseBootstrapStatus.timedOut);
      expect(sw.elapsedMilliseconds, lessThan(1000));
      expect(bootstrap.isReady, isFalse);
    });

    test('المراقب يستقبل starting ثم ready', () async {
      final seen = <SupabaseBootstrapStatus>[];
      final bootstrap = SupabaseBootstrap(
        initializer: () async {},
        onStatusChanged: seen.add,
      );

      await bootstrap.start();

      expect(seen.first, SupabaseBootstrapStatus.starting);
      expect(seen.last, SupabaseBootstrapStatus.ready);
    });

    test('مراقب مكسور لا يُسقط التهيئة', () async {
      final bootstrap = SupabaseBootstrap(
        initializer: () async {},
        onStatusChanged: (_) => throw StateError('observer'),
      );

      await expectLater(bootstrap.start(), completes);
      expect(bootstrap.status, SupabaseBootstrapStatus.ready);
    });
  });

  group('startAfterFirstFrame — غير حاجب', () {
    testWidgets('لا تهيئة قبل رسم أول إطار', (WidgetTester tester) async {
      int calls = 0;
      final bootstrap = SupabaseBootstrap(initializer: () async {
        calls++;
      });

      // جدولة فقط — تعود فورًا.
      bootstrap.startAfterFirstFrame();

      expect(bootstrap.status, SupabaseBootstrapStatus.idle);
      expect(calls, 0, reason: 'لا يجوز لمس الشبكة قبل أول إطار');

      // رسم إطار ⇒ يُنفَّذ النداء المؤجّل.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(bootstrap.status, SupabaseBootstrapStatus.ready);
      expect(calls, 1);
    });

    testWidgets('الفشل بعد أول إطار لا يصل إلى الواجهة', (WidgetTester tester) async {
      final bootstrap = SupabaseBootstrap(
        initializer: () async => throw const SocketException('offline'),
      );

      bootstrap.startAfterFirstFrame();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(bootstrap.status, SupabaseBootstrapStatus.failed);
      // الواجهة رُسمت بلا استثناءات.
      expect(tester.takeException(), isNull);
    });

    testWidgets('الجدولة مرة واحدة فقط', (WidgetTester tester) async {
      int calls = 0;
      final bootstrap = SupabaseBootstrap(initializer: () async {
        calls++;
      });

      bootstrap.startAfterFirstFrame();
      bootstrap.startAfterFirstFrame();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(calls, 1);
    });
  });

  group('ضمان الهوية بعد الجهوزية (S3)', () {
    test('نجاح التهيئة ⇒ يُنادى ضامن الهوية مرة واحدة', () async {
      int identityCalls = 0;
      final bootstrap = SupabaseBootstrap(
        initializer: () async {},
        identityStarter: () async => identityCalls++,
      );

      await bootstrap.start();
      // الضامن يُطلق في الخلفية بلا انتظار.
      await Future<void>.delayed(Duration.zero);

      expect(bootstrap.status, SupabaseBootstrapStatus.ready);
      expect(identityCalls, 1);
      expect(bootstrap.isReady, isTrue);
    });

    test('فشل التهيئة ⇒ لا تُحاوَل المصادقة إطلاقًا', () async {
      bool started = false;
      final bootstrap = SupabaseBootstrap(
        initializer: () async => throw const SocketException('offline'),
        identityStarter: () async => started = true,
      );

      await bootstrap.start();
      await Future<void>.delayed(Duration.zero);

      expect(bootstrap.status, SupabaseBootstrapStatus.failed);
      expect(started, isFalse, reason: 'بلا عميل لا مصادقة');
    });

    test('انفجار الضامن لا يغيّر حالة الجهوزية ولا يرمي', () async {
      final bootstrap = SupabaseBootstrap(
        initializer: () async {},
        identityStarter: () async => throw StateError('auth boom'),
      );

      await expectLater(bootstrap.start(), completes);
      await Future<void>.delayed(Duration.zero);

      expect(bootstrap.status, SupabaseBootstrapStatus.ready);
    });

    test('بلا ضامن هوية (اختبارات S1) ⇒ لا شيء يُنفَّذ', () async {
      int calls = 0;
      final bootstrap = SupabaseBootstrap(initializer: () async => calls++);

      await bootstrap.start();
      await Future<void>.delayed(Duration.zero);

      expect(calls, 1);
      expect(bootstrap.isReady, isTrue);
    });
  });

  group('إقلاع بلا إنترنت', () {
    test('كل الحالات غير الجاهزة تبقى آمنة للاستخدام', () async {
      for (final initializer in <SupabaseInitializer>[
        () async => throw const SocketException('no network'),
        () async => throw StateError('secure storage unavailable'),
      ]) {
        final bootstrap = SupabaseBootstrap(initializer: initializer);
        await bootstrap.start();
        expect(bootstrap.isReady, isFalse);
        expect(bootstrap.status, SupabaseBootstrapStatus.failed);
      }
    });
  });
}
