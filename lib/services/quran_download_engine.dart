import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'quran_download_index.dart';
import 'quran_download_progress.dart';

/// حالة مهمة تنزيل سورة.
enum QuranDownloadStatus {
  /// لا ملفات ولا طلب بعد.
  idle,

  /// تعمل الآن.
  running,

  /// أوقفها المستخدم (الملفات المكتملة محفوظة، لا حذف).
  paused,

  /// كل آيات السورة محفوظة بحجم صالح.
  completed,

  /// تعطّلت (شبكة/ملف تالف من المصدر) ويمكن إعادة المحاولة.
  failed,
}

/// مهمة تنزيل سورة لقارئ واحد.
///
/// الاکتمال يُقرأ من **الملفات**؛ [progress] عدّاد للعرض يُعاد ضبطه من القرص.
class QuranDownloadTask {
  QuranDownloadTask({
    required this.reciterId,
    required this.surah,
    required List<int> ayahNumbers,
    required this.dirPath,
  })  : ayahNumbers = List<int>.unmodifiable(ayahNumbers),
        progress = SurahDownloadProgress(totalAyahs: ayahNumbers.length);

  final String reciterId;
  final int surah;
  final List<int> ayahNumbers;
  final String dirPath;

  final SurahDownloadProgress progress;
  QuranDownloadStatus status = QuranDownloadStatus.idle;
  String? lastError;
  int createdAtMs = DateTime.now().millisecondsSinceEpoch;
  int updatedAtMs = DateTime.now().millisecondsSinceEpoch;

  /// مُقيَّد في الذاكرة فقط (يُعاد تزويده عند الاستئناف بعد إعادة التشغيل).
  String Function(int ayah)? urlFor;

  bool _stopRequested = false;
  bool _relaunchRequested = false;

  String get key => QuranDownloadLock.keyFor(reciterId, surah);
  int get total => progress.totalAyahs;
  int get done => progress.doneAyahs;
  double get value => progress.value;
  int get percent => progress.percent;
  bool get isComplete => progress.isComplete;
  bool get running => status == QuranDownloadStatus.running;
  bool get paused => status == QuranDownloadStatus.paused;
  bool get failed => status == QuranDownloadStatus.failed;
  bool get canPause => running;
  bool get canResume => (paused || failed) && !progress.isComplete;

  String fileNameFor(int ayah) =>
      'azkari_ayah_${reciterId}_s${surah}_a$ayah.mp3';
  String pathFor(int ayah) => '$dirPath/${fileNameFor(ayah)}';
  String partPathFor(int ayah) => '${pathFor(ayah)}.part';

  void markUpdated() => updatedAtMs = DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'reciterId': reciterId,
        'surah': surah,
        'ayahs': ayahNumbers,
        'dir': dirPath,
        'status': status.name,
        'error': lastError,
        'createdAt': createdAtMs,
        'updatedAt': updatedAtMs,
      };

  /// استعادة لقطة محفوظة: الحالة تُعامل كـ«متوقفة» (تكملة بيد المستخدم)،
  /// والعدّ يُصحَّح لاحقًا من الملفات عبر `refreshFromDisk`.
  static QuranDownloadTask? fromJson(Map<String, dynamic> json) {
    final reciterId = json['reciterId'];
    final surah = json['surah'];
    final dir = json['dir'];
    final ayahs = json['ayahs'];
    if (reciterId is! String || surah is! int || dir is! String) return null;
    if (ayahs is! List) return null;
    final numbers = <int>[
      for (final a in ayahs)
        if (a is int && a > 0) a,
    ];
    if (numbers.isEmpty) return null;
    final task = QuranDownloadTask(
      reciterId: reciterId,
      surah: surah,
      ayahNumbers: numbers,
      dirPath: dir,
    );
    task.status = json['status'] == QuranDownloadStatus.failed.name
        ? QuranDownloadStatus.failed
        : QuranDownloadStatus.paused;
    task.lastError = json['error'] as String?;
    final created = json['createdAt'];
    final updated = json['updatedAt'];
    if (created is int) task.createdAtMs = created;
    if (updated is int) task.updatedAtMs = updated;
    return task;
  }
}

/// دالة تنزيل بايتات آية (تُحقن في الاختبارات بلا شبكة).
typedef QuranAyahFetcher = Future<List<int>> Function(Uri url);

/// محرّك تنزيل القرآن: مستقل عن أي شاشة، يستمر عند الانتقال، ويُستأنف بعد
/// إعادة التشغيل، ولا يعتبر أي سجل بديلًا عن فحص الملفات.
class QuranDownloadEngine extends ChangeNotifier {
  QuranDownloadEngine({QuranAyahFetcher? fetcher}) : _fetcher = fetcher;

  /// المحرّك المشترك في التطبيق.
  static QuranDownloadEngine instance = QuranDownloadEngine();

  QuranAyahFetcher? _fetcher;

  /// حفظ لقطة الحالة (يُسجَّل من التطبيق في SharedPreferences).
  Future<void> Function(String json)? persist;

  final Map<String, QuranDownloadTask> _tasks = <String, QuranDownloadTask>{};
  final Map<String, Future<void>> _loops = <String, Future<void>>{};

  List<QuranDownloadTask> get tasks => _tasks.values.toList(growable: false);

  QuranDownloadTask? taskFor(String reciterId, int surah) =>
      _tasks[QuranDownloadLock.keyFor(reciterId, surah)];

  bool isBusy(String reciterId, int surah) =>
      taskFor(reciterId, surah)?.running ?? false;

  static Future<List<int>> defaultFetcher(Uri url) async {
    final client = HttpClient();
    try {
      final request =
          await client.getUrl(url).timeout(const Duration(seconds: 30));
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: url);
      }
      final bytes = <int>[];
      await for (final chunk in response) {
        bytes.addAll(chunk);
      }
      return bytes;
    } finally {
      client.close(force: true);
    }
  }

  Future<List<int>> _fetch(Uri url) => (_fetcher ?? defaultFetcher)(url);

  /// يبدأ تنزيلًا جديدًا أو يكمّل القائم لنفس (القارئ، السورة).
  QuranDownloadTask startOrResume({
    required String reciterId,
    required int surah,
    required List<int> ayahNumbers,
    required Directory dir,
    required String Function(int ayah) urlFor,
  }) {
    final key = QuranDownloadLock.keyFor(reciterId, surah);
    final existing = _tasks[key];
    if (existing != null) {
      if (existing.running) return existing;
      existing.urlFor = urlFor;
      _launch(existing);
      return existing;
    }
    final task = QuranDownloadTask(
      reciterId: reciterId,
      surah: surah,
      ayahNumbers: ayahNumbers,
      dirPath: dir.path,
    )..urlFor = urlFor;
    _tasks[key] = task;
    _launch(task);
    return task;
  }

  /// يستأنف/يعيد المحاولة لمهمة محفوظة (بعد إعادة تشغيل التطبيق مثلًا).
  QuranDownloadTask? resume(
    String reciterId,
    int surah, {
    String Function(int ayah)? urlFor,
  }) {
    final task = taskFor(reciterId, surah);
    if (task == null) return null;
    if (urlFor != null) task.urlFor = urlFor;
    if (task.running) return task;
    if (task.urlFor == null) return task;
    _launch(task);
    return task;
  }

  void resumeAll({String Function(QuranDownloadTask task, int ayah)? urlFor}) {
    for (final task in _tasks.values.toList(growable: false)) {
      if (task.running || !task.canResume) continue;
      if (urlFor != null) task.urlFor = (ayah) => urlFor(task, ayah);
      if (task.urlFor != null) _launch(task);
    }
  }

  void _launch(QuranDownloadTask task) {
    if (task.running) return;
    if (_loops[task.key] != null) {
      // الحلقة السابقة تُنهي آيتها الحالية: نطلب إعادة الإطلاق بعدها بدل
      // إسقاط الطلب (استئناف سريع بعد إيقاف).
      task._relaunchRequested = true;
      return;
    }
    _launchNow(task);
  }

  void _launchNow(QuranDownloadTask task) {
    if (!QuranDownloadLock.tryAcquire(task.reciterId, task.surah)) {
      // تنزيل آخر يملك الملفات نفسها الآن.
      task.status = QuranDownloadStatus.paused;
      notifyListeners();
      return;
    }
    task._stopRequested = false;
    task.status = QuranDownloadStatus.running;
    task.lastError = null;
    task.markUpdated();
    notifyListeners();
    _persistSoon();
    final future = _run(task);
    _loops[task.key] = future;
    future.whenComplete(() {
      _loops.remove(task.key);
      // استئناف طُلب أثناء إنهاء الحلقة السابقة.
      if (task._relaunchRequested) {
        task._relaunchRequested = false;
        _launch(task);
      }
    });
  }

  Future<void> _run(QuranDownloadTask task) async {
    try {
      final dir = Directory(task.dirPath);
      if (!await dir.exists()) await dir.create(recursive: true);
      for (final ayah in task.ayahNumbers) {
        if (task._stopRequested) break;
        final file = File(task.pathFor(ayah));
        final valid = await file.exists() &&
            await file.length() >= QuranDownloads.kMinUsableBytes;
        if (valid) {
          task.progress.markDone(ayah);
          continue;
        }
        final urlFor = task.urlFor;
        if (urlFor == null) throw StateError('لا يوجد مصدر تنزيل لهذه المهمة');
        final bytes = await _fetch(Uri.parse(urlFor(ayah)));
        if (bytes.length < QuranDownloads.kMinUsableBytes) {
          throw StateError('ملف صغير/تالف من المصدر (${bytes.length} بايت)');
        }
        // كتابة ذرية: مؤقت ثم إعادة تسمية ⇒ لا يُحتسب ملف نصف مكتوب.
        final part = File(task.partPathFor(ayah));
        await part.writeAsBytes(bytes, flush: true);
        await part.rename(task.pathFor(ayah));
        task.progress.markDone(ayah);
        task.markUpdated();
        notifyListeners();
        _persistSoon();
      }
      if (task._stopRequested) {
        task.status = QuranDownloadStatus.paused;
      } else if (task.progress.isComplete) {
        task.status = QuranDownloadStatus.completed;
      } else {
        task.status = QuranDownloadStatus.paused;
      }
    } catch (e) {
      // نحتفظ بكل ملف سليم، والحالة قابلة لإعادة المحاولة.
      task.status = QuranDownloadStatus.failed;
      task.lastError = e.toString();
    } finally {
      QuranDownloadLock.release(task.reciterId, task.surah);
      task.markUpdated();
      notifyListeners();
      _persistSoon();
    }
  }

  void pause(String reciterId, int surah) {
    final task = taskFor(reciterId, surah);
    if (task == null) return;
    task._relaunchRequested = false;
    if (!task.running) return;
    task._stopRequested = true;
    task.status = QuranDownloadStatus.paused;
    task.markUpdated();
    notifyListeners();
    _persistSoon();
  }

  void pauseAll() {
    for (final task in _tasks.values.toList(growable: false)) {
      if (task.running) pause(task.reciterId, task.surah);
    }
  }

  /// تنسيق مهمة بعد حذف ملفاتها (أو حذف التنزيل كله) من مدير التنزيلات.
  void forget(String reciterId, int surah) {
    _tasks.remove(QuranDownloadLock.keyFor(reciterId, surah));
    notifyListeners();
    _persistSoon();
  }

  /// يُصحّح العدّ والحالة من **الملفات الفعلية**.
  Future<void> refreshFromDisk(QuranDownloadTask task,
      {bool notify = true}) async {
    var complete = true;
    final valid = <int>{};
    for (final ayah in task.ayahNumbers) {
      final file = File(task.pathFor(ayah));
      final ok = await file.exists() &&
          await file.length() >= QuranDownloads.kMinUsableBytes;
      if (ok) {
        valid.add(ayah);
      } else {
        complete = false;
      }
    }
    // إعادة بناء العدّ من القرص: علامة ملف محذوف/تالف لا تبقى محسوبة.
    task.progress.reset();
    for (final ayah in valid) {
      task.progress.markDone(ayah);
    }
    if (!task.running) {
      if (complete && task.progress.isComplete) {
        task.status = QuranDownloadStatus.completed;
      } else if (task.status == QuranDownloadStatus.completed) {
        // كان مكتملًا ثم نُقص ملف ⇒ لا يجوز أن يبقى «مكتمل».
        task.status = QuranDownloadStatus.paused;
      }
    }
    task.markUpdated();
    if (notify) notifyListeners();
  }

  /// ينتظر انتهاء الحلقة الجارية لمهمة (للواجهة وللاختبارات).
  Future<void> idleFor(String reciterId, int surah) async {
    final future = _loops[QuranDownloadLock.keyFor(reciterId, surah)];
    if (future != null) await future;
  }

  // ─── لقطة الحالة بين التشغيلات (لا تُعتبر دليل اكتمال) ───

  String exportJson() => jsonEncode(<String, dynamic>{
        'version': 1,
        'tasks': [for (final t in _tasks.values) t.toJson()],
      });

  void restoreFromJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['tasks'] is! List) return;
      for (final item in (decoded['tasks'] as List)) {
        if (item is! Map) continue;
        final task =
            QuranDownloadTask.fromJson(Map<String, dynamic>.from(item));
        if (task == null) continue;
        _tasks.putIfAbsent(task.key, () => task);
      }
      notifyListeners();
    } catch (_) {
      // لقطة تالفة: تُتجاهل والملفات تبقى المرجع.
    }
  }

  void _persistSoon() {
    final writer = persist;
    if (writer == null) return;
    final payload = exportJson();
    // فشل الحفظ لا يُسقط التنزيل.
    writer(payload).catchError((Object _) {});
  }

  @visibleForTesting
  void resetForTests() {
    _tasks.clear();
    _loops.clear();
    persist = null;
    _fetcher = null;
    notifyListeners();
  }

  @visibleForTesting
  void setFetcherForTests(QuranAyahFetcher fetcher) => _fetcher = fetcher;
}
