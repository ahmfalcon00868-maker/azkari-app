/// عميل قناة الذكر العائم الأصلي (`com.flc.azkari/overlay`).
///
/// كل ما يخص النافذة (الخدمة الأمامية، نافذة `TYPE_APPLICATION_OVERLAY`،
/// الحركة، الاختفاء، الإشعار) يجري في Kotlin؛ هذه الطبقة تنقل الأوامر وتستقبل
/// الأحداث. لا `catch` صامت: كل فشل يُحفظ في [lastError] ويُبلَّغ للواجهة.
library;

import 'dart:async';

import 'package:flutter/services.dart';

/// أنواع أحداث الخدمة الأصلية.
enum ZikrOverlayEventKind {
  started,
  shown,
  hidden,
  stopped,
  permissionMissing,
  windowFailed,
  startFailed,
  empty,
  unknown,
}

/// حدث واحد من الخدمة.
class ZikrOverlayEvent {
  const ZikrOverlayEvent(this.kind, {this.detail});

  final ZikrOverlayEventKind kind;

  /// نص الذكر المعروض (لحدث `shown`) أو رسالة الخطأ (للأعطال).
  final String? detail;

  static ZikrOverlayEventKind parse(String? raw) {
    switch (raw) {
      case 'running':
        return ZikrOverlayEventKind.started;
      case 'shown':
        return ZikrOverlayEventKind.shown;
      case 'hidden':
        return ZikrOverlayEventKind.hidden;
      case 'stopped':
        return ZikrOverlayEventKind.stopped;
      case 'permission_missing':
        return ZikrOverlayEventKind.permissionMissing;
      case 'window_failed':
        return ZikrOverlayEventKind.windowFailed;
      case 'start_failed':
        return ZikrOverlayEventKind.startFailed;
      case 'empty':
        return ZikrOverlayEventKind.empty;
      default:
        return ZikrOverlayEventKind.unknown;
    }
  }
}

/// نصوص الإشعار والنافذة، تُمرَّر مترجمة من الواجهة.
class ZikrOverlayTexts {
  const ZikrOverlayTexts({
    required this.brand,
    required this.channelName,
    required this.channelDesc,
    required this.notificationTitle,
    required this.notificationBody,
    required this.notificationStop,
    required this.closeLabel,
  });

  final String brand;
  final String channelName;
  final String channelDesc;
  final String notificationTitle;
  final String notificationBody;
  final String notificationStop;
  final String closeLabel;

  Map<String, String> toMap() => <String, String>{
        'brand': brand,
        'channelName': channelName,
        'channelDesc': channelDesc,
        'notifTitle': notificationTitle,
        'notifBody': notificationBody,
        'notifStop': notificationStop,
        'close': closeLabel,
      };
}

/// الأخطاء التي قد تصل من الجانب الأصلي.
class ZikrOverlayException implements Exception {
  const ZikrOverlayException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'ZikrOverlayException($code): $message';
}

class ZikrOverlayService {
  ZikrOverlayService._();

  static final ZikrOverlayService instance = ZikrOverlayService._();

  /// اسم القناة المشترك مع `ZikrOverlayBridge.CHANNEL` في Kotlin.
  static const String channelName = 'com.flc.azkari/overlay';

  static const MethodChannel channel = MethodChannel(channelName);

  final StreamController<ZikrOverlayEvent> _events =
      StreamController<ZikrOverlayEvent>.broadcast();

  Stream<ZikrOverlayEvent> get events => _events.stream;

  /// آخر حالة أبلغت بها الخدمة (اسم خام للعرض في التشخيص).
  String lastState = 'idle';

  /// آخر خطأ حقيقي — لا يُبتلع أبدًا.
  String? lastError;

  bool _handlerSet = false;

  /// يُسجّل مستمع القناة مرة واحدة فقط.
  void ensureHandler() {
    if (_handlerSet) return;
    _handlerSet = true;
    channel.setMethodCallHandler((MethodCall call) async {
      if (call.method != 'state') return null;
      final args = call.arguments;
      Map<Object?, Object?> map = const <Object?, Object?>{};
      if (args is Map) map = args;
      final rawState = map['state']?.toString();
      final detail = map['detail']?.toString();
      lastState = rawState ?? lastState;
      if (detail != null && detail.isNotEmpty) lastError = detail;
      final kind = ZikrOverlayEvent.parse(rawState);
      if (!_events.isClosed) {
        _events.add(ZikrOverlayEvent(kind, detail: detail));
      }
      return null;
    });
  }

  Future<T?> _invoke<T>(String method, [Map<String, Object?>? args]) async {
    ensureHandler();
    try {
      final result = await channel.invokeMethod<T>(method, args);
      if (method != 'diagnostics') lastError = null;
      return result;
    } on MissingPluginException catch (e) {
      lastError = 'MissingPluginException: ${e.message ?? method}';
      return null;
    } on PlatformException catch (e) {
      lastError = '${e.code}: ${e.message ?? ''}';
      return null;
    }
  }

  /// التحقق الفعلي من صلاحية «الظهور فوق التطبيقات».
  Future<bool> isPermissionGranted() async =>
      await _invoke<bool>('isPermissionGranted') ?? false;

  /// فتح شاشة صلاحية النظام. يعود المستخدم إلى التطبيق ونعيد التحقق عند العودة.
  Future<bool> requestPermission() async =>
      await _invoke<bool>('requestPermission') ?? false;

  /// تشغيل الخدمة (مع إظهار ذكر الآن ما لم يُطلب خلاف ذلك).
  ///
  /// [items] قاعدة الأذكار كاملة (نص + مصدر + تصنيف). الاختيار والجدولة
  /// والعرض كلها في الخدمة الأصلية، ولا تعتمد على بقاء شاشة Flutter مفتوحة.
  Future<bool> start({
    required List<Map<String, String>> items,
    required int intervalMinutes,
    required ZikrOverlayTexts texts,
    bool showNow = true,
  }) async {
    final ok = await _invoke<bool>('start', <String, Object?>{
      'items': items,
      'intervalMinutes': intervalMinutes,
      'texts': texts.toMap(),
      'showNow': showNow,
    });
    return ok ?? false;
  }

  /// إظهار ذكر الآن دون إعادة تشغيل (أو بدء الخدمة إن كانت متوقفة).
  Future<bool> showNow({
    required List<Map<String, String>> items,
    required int intervalMinutes,
    required ZikrOverlayTexts texts,
  }) async {
    final ok = await _invoke<bool>('showNow', <String, Object?>{
      'items': items,
      'intervalMinutes': intervalMinutes,
      'texts': texts.toMap(),
    });
    return ok ?? false;
  }

  /// تحديث المدة فقط مع الخدمة العاملة.
  Future<bool> configure({
    required int intervalMinutes,
    ZikrOverlayTexts? texts,
  }) async {
    final ok = await _invoke<bool>('configure', <String, Object?>{
      'intervalMinutes': intervalMinutes,
      if (texts != null) 'texts': texts.toMap(),
    });
    return ok ?? false;
  }

  /// إيقاف كامل: إزالة النافذة + الإشعار + الخدمة.
  Future<bool> stop() async => await _invoke<bool>('stop') ?? false;

  Future<bool> isRunning() async => await _invoke<bool>('isRunning') ?? false;

  /// تشخيص كامل لعرضه في الإعدادات أو إرساله في تقرير عطل.
  Future<Map<String, Object?>> diagnostics() async {
    final raw = await _invoke<Map<Object?, Object?>>('diagnostics');
    final result = <String, Object?>{};
    if (raw != null) {
      raw.forEach((key, value) {
        result[key.toString()] = value;
      });
    }
    result['lastError'] = lastError;
    return result;
  }
}
