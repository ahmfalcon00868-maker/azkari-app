import 'package:flutter/services.dart';

/// قراءة تقرير آخر عطل أصلي (Crash) من الطبقة الأصلية.
///
/// الانهيارات الأصلية (مثل `Unable to start receiver`) لا يُراها Dart، فتلتقطها
/// `CrashRecorder.kt` في الملف والتفضيلات. هذه الخدمة تتيح للتطبيق عرض المختصر
/// ونسخ **النص الكامل** (النوع + الرسالة + Caused by + كل الـ stack trace مع
/// اسم الملف ورقم السطر) إلى الحافظة، ليُرسَل كما هو دون الحاجة إلى حاسوب.
class CrashReportService {
  CrashReportService._();

  static final CrashReportService instance = CrashReportService._();

  static const MethodChannel _channel = MethodChannel('com.flc.azkari/crash');

  /// آخر تقرير كامل، أو null إن لم يكن هناك انهيار مسجَّل.
  Future<String?> last() async {
    try {
      final text = await _channel.invokeMethod<String>('last');
      if (text == null || text.trim().isEmpty) return null;
      return text;
    } catch (_) {
      return null;
    }
  }

  /// مختصر سطرين لعرضه في الإعدادات.
  Future<String?> summary() async {
    try {
      final text = await _channel.invokeMethod<String>('summary');
      if (text == null || text.trim().isEmpty) return null;
      return text;
    } catch (_) {
      return null;
    }
  }

  Future<bool> clear() async {
    try {
      final ok = await _channel.invokeMethod<bool>('clear');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
