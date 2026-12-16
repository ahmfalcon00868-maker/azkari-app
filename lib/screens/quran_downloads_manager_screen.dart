import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/quran_download_engine.dart';
import '../services/quran_download_index.dart';
import '../services/quran_download_progress.dart';
import 'quran_screen.dart'
    show kReciters, QuranDataRepository, QuranReciter, SurahReaderScreen,
        everyAyahAyahUrl;

/// مدير تنزيلات القرآن: حالة كل سورة لكل قارئ، تحكم كامل (إيقاف/استئناف/
/// حذف/تحقق/معلومات)، وفتح السورة بلا تشغيل تلقائي ولا تنزيل تلقائي.
///
/// قواعد الشاشة:
/// - الملفات هي المرجع: الحالة تُقرأ من القرص، لا من سجل محفوظ.
/// - التنزيل يجري في محرّك مشترك مستقل عن الشاشة ⇒ يكمل عند مغادرتها،
///   ويظهر هنا بالحالة نفسها التي يظهر بها في شاشة التلاوة.
/// - الإيقاف المؤقت لا يحذف شيئًا؛ والاستئناف يجلب المفقود فقط.
/// - الحذف بطلب صريح + تأكيد، ولـ(قارئ + سورة) واحدة فقط.
class QuranDownloadsManagerScreen extends StatefulWidget {
  const QuranDownloadsManagerScreen({
    super.key,
    required this.prefs,
    required this.appLang,
    this.isDarkMode = true,
    this.isEnglish = false,
    this.fontScale = 1.0,
    this.onChanged,
    this.onSurahCompleted,
  });

  final SharedPreferences prefs;
  final String appLang;
  final bool isDarkMode;
  final bool isEnglish;
  final double fontScale;
  final VoidCallback? onChanged;
  final VoidCallback? onSurahCompleted;

  @override
  State<QuranDownloadsManagerScreen> createState() =>
      _QuranDownloadsManagerScreenState();
}

class _QuranDownloadsManagerScreenState extends State<QuranDownloadsManagerScreen> {
  bool _loading = true;
  QuranDownloadIndex? _index;
  String? _busyKey;

  QuranDownloadEngine get _engine => QuranDownloadEngine.instance;

  String tr(String ar, String en, [String? trText]) {
    if (widget.appLang == 'tr') return trText ?? en;
    if (widget.appLang == 'en') return en;
    return ar;
  }

  @override
  void initState() {
    super.initState();
    _engine.addListener(_onEngineChanged);
    _bootstrap();
  }

  @override
  void dispose() {
    _reloadDebounce?.cancel();
    _engine.removeListener(_onEngineChanged);
    super.dispose();
  }

  Timer? _reloadDebounce;

  void _onEngineChanged() {
    if (!mounted) return;
    setState(() {});
    // مسح مؤجَّل (لا مع كل آية) لتحديث الأحجام والاكتمال من الملفات.
    _reloadDebounce?.cancel();
    _reloadDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _reload(showSpinner: false);
    });
  }

  Future<void> _bootstrap() async {
    try {
      await QuranDataRepository.ensureLoaded();
    } catch (_) {
      // بلا أصول محمّلة نعرض «سورة N» فقط؛ لا نُسقط الشاشة.
    }
    await _reload();
  }

  Future<void> _reload({bool showSpinner = true}) async {
    if (mounted && showSpinner) setState(() => _loading = true);
    Directory? dir;
    try {
      dir = await getApplicationDocumentsDirectory();
    } catch (_) {
      dir = null;
    }
    if (dir == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    // تصحيح كل مهمة من الملفات الفعلية (لا نثق بالحالة المحفوظة).
    for (final task in _engine.tasks) {
      // notify=false: لا نُعيد إدخال الشاشة في مسح لا نهائي.
      await _engine.refreshFromDisk(task, notify: false);
    }
    QuranDownloadIndex index;
    try {
      index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kQuranAyahCounts,
      );
    } catch (_) {
      index = QuranDownloadIndex.empty(kQuranAyahCounts);
    }
    if (!mounted) return;
    setState(() {
      _index = index;
      _loading = false;
    });
  }

  String _reciterName(String id) {
    for (final r in kReciters) {
      if (r.id == id) return widget.appLang == 'ar' ? r.nameAr : r.nameEn;
    }
    return id;
  }

  QuranReciter? _reciterById(String id) {
    for (final r in kReciters) {
      if (r.id == id) return r;
    }
    return null;
  }

  String _surahName(int number) {
    final list = QuranDataRepository.surahs;
    if (number >= 1 && number <= list.length) {
      final name = (list[number - 1]['name'] ?? '').toString();
      if (name.isNotEmpty) return name;
    }
    return tr('سورة $number', 'Surah $number', 'Sure $number');
  }

  int _expectedAyahs(int surah) => kQuranAyahCounts[surah] ?? 0;

  // ─── حالات العرض ───────────────────────────────────────────────

  QuranDownloadTask? _taskFor(String reciterId, int surah) =>
      _engine.taskFor(reciterId, surah);

  bool _isComplete(String reciterId, int surah) {
    final task = _taskFor(reciterId, surah);
    if (task != null && !task.running) {
      if (task.isComplete) return true;
      if (task.progress.doneAyahs > 0) {
        // المهمة تعرف ملفاتها بدقة؛ اكتمالها يعني اكتمال السورة.
        return false;
      }
    }
    final coverage = _index?.coverageOf(reciterId);
    return coverage?.hasSurah(surah) ?? false;
  }

  int _doneAyahs(String reciterId, int surah) {
    final task = _taskFor(reciterId, surah);
    if (task != null && task.progress.doneAyahs > 0) return task.done;
    return _index?.coverageOf(reciterId)?.ayahCountFor(surah) ?? 0;
  }

  String _stateText(QuranDownloadTask? task, bool complete) {
    if (task != null) {
      switch (task.status) {
        case QuranDownloadStatus.running:
          return tr('جارٍ التنزيل…', 'Downloading…', 'İndiriliyor…');
        case QuranDownloadStatus.paused:
          return tr('متوقف مؤقتًا — يمكنك الاستئناف',
              'Paused — you can resume', 'Duraklatıldı — sürdürebilirsiniz');
        case QuranDownloadStatus.failed:
          return tr('تعطّل — أعد المحاولة', 'Stopped — retry',
              'Durdu — yeniden deneyin');
        case QuranDownloadStatus.completed:
          return tr('مكتمل ✓', 'Complete ✓', 'Tamam ✓');
        case QuranDownloadStatus.idle:
          break;
      }
    }
    return complete
        ? tr('مكتمل ✓', 'Complete ✓', 'Tamam ✓')
        : tr('غير مكتمل', 'Incomplete', 'Eksik');
  }

  // ─── إجراءات ─────────────────────────────────────────────────

  String Function(int ayah)? _urlFor(String reciterId, int surah) {
    final reciter = _reciterById(reciterId);
    if (reciter == null) return null;
    return (ayah) => everyAyahAyahUrl(reciter, surah, ayah);
  }

  Future<void> _startDownload(String reciterId, int surah, {bool explicit = true}) async {
    final total = _expectedAyahs(surah);
    if (total <= 0) return;
    final urlFor = _urlFor(reciterId, surah);
    if (urlFor == null) return;
    final task = _taskFor(reciterId, surah);
    if (task != null && task.isComplete) {
      if (explicit) {
        _toast(tr('السورة محمّلة كاملة بالفعل — لا إعادة تحميل.',
            'Already complete — nothing to download.',
            'Zaten tamam — yeniden indirilmez.'));
      }
      return;
    }
    if (task != null && task.running) return;
    final dir = await getApplicationDocumentsDirectory();
    _engine.startOrResume(
      reciterId: reciterId,
      surah: surah,
      ayahNumbers: <int>[for (var a = 1; a <= total; a++) a],
      dir: dir,
      urlFor: urlFor,
    );
    if (mounted) setState(() {});
  }

  void _pause(String reciterId, int surah) {
    _engine.pause(reciterId, surah);
    setState(() {});
  }

  void _resume(String reciterId, int surah) {
    final urlFor = _urlFor(reciterId, surah);
    if (urlFor == null) return;
    _engine.resume(reciterId, surah, urlFor: urlFor);
    setState(() {});
  }

  void _pauseAll() {
    _engine.pauseAll();
    setState(() {});
  }

  void _resumeAll() {
    _engine.resumeAll(
      urlFor: (task, ayah) => _urlFor(task.reciterId, task.surah)?.call(ayah) ??
          '',
    );
    setState(() {});
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  /// قائمة سياقية تعتمد على الحالة، بلا تكرار ما يظهر على البطاقة.
  Future<void> _showSurahMenu(String reciterId, int surah) async {
    final task = _taskFor(reciterId, surah);
    final complete = _isComplete(reciterId, surah);
    final running = task?.running ?? false;
    final canResume = task != null && task.canResume;
    final failed = task?.failed ?? false;

    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              title: Text(
                '${_surahName(surah)} • ${_reciterName(reciterId)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                _stateText(task, complete),
                style: const TextStyle(fontSize: 11.5),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              key: const ValueKey('menu-play-now'),
              leading: const Icon(Icons.play_arrow_rounded),
              title: Text(tr('تشغيل الآن', 'Play now', 'Şimdi çal')),
              subtitle: complete
                  ? Text(tr('من الملفات المحفوظة', 'From saved files', 'Kayıtlı dosyalardan'),
                      style: const TextStyle(fontSize: 11))
                  : Text(
                      tr('لا توجد نسخة محلية كاملة — سيُشغَّل بالبث',
                          'No complete local copy — will stream',
                          'Tam yerel kopya yok — akış kullanılacak'),
                      style: const TextStyle(fontSize: 11)),
              onTap: () => Navigator.pop(sheetCtx, 'play'),
            ),
            if (!complete)
              ListTile(
                key: const ValueKey('menu-download-now'),
                leading: const Icon(Icons.download_rounded),
                title: Text(
                  running
                      ? tr('التنزيل جارٍ', 'Download running', 'İndirme sürüyor')
                      : (task != null && task.progress.doneAyahs > 0
                          ? tr('استئناف التنزيل', 'Resume download', 'İndirmeyi sürdür')
                          : tr('تنزيل الآن', 'Download now', 'Şimdi indir')),
                ),
                subtitle: Text(
                  tr('يجلب الملفات الناقصة فقط',
                      'Fetches missing files only', 'Yalnızca eksikleri indirir'),
                  style: const TextStyle(fontSize: 11),
                ),
                enabled: !running,
                onTap: running ? null : () => Navigator.pop(sheetCtx, 'download'),
              ),
            if (running)
              ListTile(
                key: const ValueKey('menu-pause'),
                leading: const Icon(Icons.pause_circle_outline_rounded),
                title: Text(tr('إيقاف مؤقت', 'Pause', 'Duraklat')),
                onTap: () => Navigator.pop(sheetCtx, 'pause'),
              ),
            if (canResume)
              ListTile(
                key: const ValueKey('menu-resume'),
                leading: const Icon(Icons.play_circle_outline_rounded),
                title: Text(tr('استئناف التنزيل', 'Resume download', 'İndirmeyi sürdür')),
                onTap: () => Navigator.pop(sheetCtx, 'resume'),
              ),
            if (failed)
              ListTile(
                key: const ValueKey('menu-retry'),
                leading: const Icon(Icons.refresh_rounded),
                title: Text(tr('إعادة المحاولة', 'Retry', 'Yeniden dene')),
                onTap: () => Navigator.pop(sheetCtx, 'retry'),
              ),
            ListTile(
              key: const ValueKey('menu-verify'),
              leading: const Icon(Icons.verified_outlined),
              title: Text(tr('التحقق من السلامة', 'Verify files', 'Dosyaları doğrula')),
              onTap: () => Navigator.pop(sheetCtx, 'verify'),
            ),
            ListTile(
              key: const ValueKey('menu-info'),
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(tr('معلومات التنزيل', 'Download info', 'İndirme bilgisi')),
              onTap: () => Navigator.pop(sheetCtx, 'info'),
            ),
            if (complete || (task?.progress.doneAyahs ?? 0) > 0)
              ListTile(
                key: const ValueKey('menu-delete'),
                leading: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                title: Text(
                  tr('حذف التنزيل', 'Delete download', 'İndirmeyi sil'),
                  style: const TextStyle(color: Colors.redAccent),
                ),
                onTap: () => Navigator.pop(sheetCtx, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'play':
        await _openSurah(reciterId, surah, startPlayback: true);
        break;
      case 'download':
        await _startDownload(reciterId, surah);
        break;
      case 'pause':
        _pause(reciterId, surah);
        break;
      case 'resume':
      case 'retry':
        _resume(reciterId, surah);
        break;
      case 'verify':
        await _verify(reciterId, surah);
        break;
      case 'info':
        await _showInfo(reciterId, surah);
        break;
      case 'delete':
        await _deleteSurah(reciterId, surah);
        break;
    }
  }

  /// فتح السورة بلا تشغيل تلقائي ولا تنزيل تلقائي.
  Future<void> _openSurah(String reciterId, int surah,
      {bool startPlayback = false}) async {
    // القارئ يقرأ اختياره من التفضيلات؛ نثبّته على القارئ المطلوب صراحةً
    // حتى لا يُشغَّل قارئ آخر بصمت.
    final previous = widget.prefs.getString('quranReciterId');
    await widget.prefs.setString('quranReciterId', reciterId);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SurahReaderScreen(
          prefs: widget.prefs,
          initialSurahNumber: surah,
          isEnglish: widget.isEnglish,
          appLang: widget.appLang,
          isDarkMode: widget.isDarkMode,
          initialFontScale: widget.fontScale,
          startPlayback: startPlayback,
          onSurahCompleted: widget.onSurahCompleted,
        ),
      ),
    );
    if (!mounted) return;
    final current = widget.prefs.getString('quranReciterId');
    if (!startPlayback && previous != null && current == reciterId) {
      // فتح عادي (نقرة قصيرة) لا يغيّر اختيار القارئ الدائم — إلا إذا اختار
      // المستخدم قارئًا آخر بنفسه داخل شاشة السورة.
      await widget.prefs.setString('quranReciterId', previous);
    }
    widget.onChanged?.call();
    await _reload(showSpinner: false);
  }

  Future<void> _verify(String reciterId, int surah) async {
    final total = _expectedAyahs(surah);
    final dir = await getApplicationDocumentsDirectory();
    var present = 0;
    var missing = 0;
    var corrupt = 0;
    for (var a = 1; a <= total; a++) {
      final file = File(
          '${dir.path}/azkari_ayah_${reciterId}_s${surah}_a$a.mp3');
      if (!await file.exists()) {
        missing++;
        continue;
      }
      if (await file.length() < QuranDownloads.kMinUsableBytes) {
        corrupt++;
        continue;
      }
      present++;
    }
    final task = _taskFor(reciterId, surah);
    if (task != null) {
      if (missing == 0 && corrupt == 0) {
        task.status = QuranDownloadStatus.completed;
      } else if (task.status == QuranDownloadStatus.completed) {
        task.status = QuranDownloadStatus.paused;
      }
    }
    await _reload(showSpinner: false);
    _toast(tr(
      'سليم: $present من $total • ناقص: $missing • تالف: $corrupt',
      'Intact: $present of $total • missing: $missing • corrupt: $corrupt',
      'Sağlam: $present / $total • eksik: $missing • bozuk: $corrupt',
    ));
  }

  Future<void> _showInfo(String reciterId, int surah) async {
    final total = _expectedAyahs(surah);
    final done = _doneAyahs(reciterId, surah);
    final bytes = _index?.coverageOf(reciterId)?.bytesFor(surah) ?? 0;
    final task = _taskFor(reciterId, surah);
    final complete = _isComplete(reciterId, surah);
    await showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(tr('معلومات التنزيل', 'Download info', 'İndirme bilgisi')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${tr('السورة', 'Surah', 'Sure')}: ${_surahName(surah)} ($surah)'),
            Text('${tr('القارئ', 'Reciter', 'Kari')}: ${_reciterName(reciterId)}'),
            Text('${tr('الآيات المحفوظة', 'Saved ayahs', 'Kayıtlı ayet')}: $done / $total'),
            Text('${tr('الحجم', 'Size', 'Boyut')}: ${formatBytes(bytes)}'),
            Text('${tr('الحالة', 'State', 'Durum')}: ${_stateText(task, complete)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: Text(tr('إغلاق', 'Close', 'Kapat')),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSurah(String reciterId, int surah) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(tr('حذف التنزيل', 'Delete download', 'İndirmeyi sil')),
        content: Text(
          tr(
            'سيتم حذف تنزيل سورة «${_surahName(surah)}» بصوت ${_reciterName(reciterId)} فقط.\n'
                'لن تُحذف أي سورة أخرى ولا أي قارئ آخر.',
            'Only “${_surahName(surah)}” by ${_reciterName(reciterId)} will be deleted.\n'
                'No other surah or reciter is touched.',
            'Yalnızca ${_reciterName(reciterId)} sesiyle “${_surahName(surah)}” silinecek.\n'
                'Başka sure veya kari etkilenmez.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: Text(tr('إلغاء', 'Cancel', 'İptal')),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-surah'),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dCtx, true),
            child: Text(tr('حذف', 'Delete', 'Sil')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    // لا نحذف تحت تنزيل جارٍ: نوقف أولًا حتى لا يُعاد كتابة الملف.
    if (_taskFor(reciterId, surah)?.running ?? false) {
      _engine.pause(reciterId, surah);
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }

    final key = QuranDownloadLock.keyFor(reciterId, surah);
    if (!mounted) return;
    setState(() => _busyKey = key);
    QuranDeleteReport report;
    try {
      final dir = await getApplicationDocumentsDirectory();
      report = await QuranDownloads.deleteSurahFiles(
        directory: dir,
        reciterId: reciterId,
        surah: surah,
      );
    } catch (_) {
      report = QuranDeleteReport(reciterId: reciterId, surah: surah)
        ..failedFiles = 1;
    }
    _engine.forget(reciterId, surah);
    await _reload(showSpinner: false);
    if (mounted) setState(() => _busyKey = null);
    widget.onChanged?.call();
    if (!mounted) return;
    _toast(
      report.failedFiles > 0
          ? tr('تعذّر حذف بعض الملفات. أعد المحاولة.',
              'Some files could not be deleted. Try again.',
              'Bazı dosyalar silinemedi. Tekrar deneyin.')
          : tr(
              'تم حذف ${report.deletedFiles} ملفًا (${formatBytes(report.freedBytes)}).',
              'Deleted ${report.deletedFiles} files (${formatBytes(report.freedBytes)}).',
              '${report.deletedFiles} dosya silindi (${formatBytes(report.freedBytes)}).',
            ),
    );
  }

  // ─── البناء ──────────────────────────────────────────────────

  bool get _hasRunning => _engine.tasks.any((t) => t.running);
  bool get _hasResumable =>
      _engine.tasks.any((t) => t.canResume);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('إدارة التنزيلات', 'Manage downloads', 'İndirmeleri yönet')),
        actions: [
          IconButton(
            tooltip: tr('تحديث', 'Refresh', 'Yenile'),
            onPressed: _loading ? null : () => _reload(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('pause-all-downloads'),
                    onPressed: _hasRunning ? _pauseAll : null,
                    icon: const Icon(Icons.pause_circle_outline_rounded, size: 18),
                    label: Text(tr('إيقاف الكل', 'Pause all', 'Tümünü duraklat'),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('resume-all-downloads'),
                    onPressed: _hasResumable ? _resumeAll : null,
                    icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                    label: Text(tr('استئناف المتوقف', 'Resume paused', 'Duraklatılanı sürdür'),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final index = _index ?? QuranDownloadIndex.empty(kQuranAyahCounts);
    final byReciter = <String, Set<int>>{};

    for (final reciterId in index.recitersWithDownloads) {
      final coverage = index.coverageOf(reciterId);
      if (coverage == null) continue;
      byReciter.putIfAbsent(reciterId, () => <int>{})
        ..addAll(coverage.surahsWithFiles);
    }
    // مهام جارية/متوقفة تظهر حتى لو لم تكتمل أي آية بعد.
    for (final task in _engine.tasks) {
      byReciter.putIfAbsent(task.reciterId, () => <int>{}).add(task.surah);
    }

    if (byReciter.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_download_outlined, size: 56, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                tr('لا توجد تنزيلات بعد', 'No downloads yet', 'Henüz indirme yok'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                tr(
                  'نزّل سورة من شاشة التلاوة (زر التحميل) لتظهر هنا.',
                  'Download a surah from the reader (download button) to see it here.',
                  'Burada görmek için okuyucudan bir sure indirin.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    final reciters = byReciter.keys.toList()
      ..sort((a, b) => (index.coverageOf(b)?.totalBytes ?? 0)
          .compareTo(index.coverageOf(a)?.totalBytes ?? 0));

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final reciterId in reciters) _buildReciterSection(reciterId, byReciter[reciterId]!),
      ],
    );
  }

  Widget _buildReciterSection(String reciterId, Set<int> surahs) {
    final coverage = _index?.coverageOf(reciterId);
    final sorted = surahs.toList()..sort();
    final completeCount = sorted.where((s) => _isComplete(reciterId, s)).length;
    final bytes = coverage?.totalBytes ?? 0;
    final reciter = _reciterById(reciterId);

    return ExpansionTile(
      key: PageStorageKey<String>('downloads-reciter-$reciterId'),
      initiallyExpanded: true,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: const Color(0xFF38BDF8).withOpacity(0.15),
        child: const Icon(Icons.person_rounded, color: Color(0xFF38BDF8), size: 20),
      ),
      title: Text(
        reciter == null
            ? reciterId
            : (widget.appLang == 'ar' ? reciter.nameAr : reciter.nameEn),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Text(
        tr(
          '$completeCount سورة مكتملة • ${formatBytes(bytes)}',
          '$completeCount complete • ${formatBytes(bytes)}',
          '$completeCount tamam • ${formatBytes(bytes)}',
        ),
        style: const TextStyle(fontSize: 11.5),
      ),
      children: [
        for (final surah in sorted) _buildSurahCard(reciterId, surah),
        const SizedBox(height: 6),
      ],
    );
  }

  Widget _buildSurahCard(String reciterId, int surah) {
    final task = _taskFor(reciterId, surah);
    final complete = _isComplete(reciterId, surah);
    final done = _doneAyahs(reciterId, surah);
    final total = _expectedAyahs(surah);
    final bytes = _index?.coverageOf(reciterId)?.bytesFor(surah) ?? 0;
    final int percent = total > 0 ? (done * 100) ~/ total : 0;

    final color = complete
        ? Colors.green
        : (task?.running ?? false)
            ? const Color(0xFF38BDF8)
            : (task?.failed ?? false)
                ? Colors.redAccent
                : Colors.orangeAccent;

    return Card(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 6),
      child: InkWell(
        key: ValueKey('download-surah-$reciterId-$surah'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openSurah(reciterId, surah),
        onLongPress: () => _showSurahMenu(reciterId, surah),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      value: percent / 100,
                      strokeWidth: 4,
                      backgroundColor: color.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  const SizedBox(height: 2),
                  // النسبة مكتوبة أسفل الدائرة، من عدّ الملفات الفعلي.
                  Text(
                    '$percent%',
                    style: TextStyle(
                        fontSize: 9.5, fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$surah • ${_surahName(surah)}',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _stateText(task, complete),
                      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$done / $total ${tr('آية', 'ayahs', 'ayet')} • ${formatBytes(bytes)}',
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (_busyKey == QuranDownloadLock.keyFor(reciterId, surah))
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: SizedBox(
                      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else if (task?.running ?? false)
                IconButton(
                  key: ValueKey('pause-surah-$reciterId-$surah'),
                  tooltip: tr('إيقاف مؤقت', 'Pause', 'Duraklat'),
                  icon: const Icon(Icons.pause_circle_outline_rounded, size: 22),
                  onPressed: () => _pause(reciterId, surah),
                )
              else if (task != null && task.canResume)
                IconButton(
                  key: ValueKey('resume-surah-$reciterId-$surah'),
                  tooltip: tr('استئناف', 'Resume', 'Sürdür'),
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 22),
                  onPressed: () => _resume(reciterId, surah),
                )
              else if (!complete)
                IconButton(
                  key: ValueKey('start-surah-$reciterId-$surah'),
                  tooltip: tr('تنزيل', 'Download', 'İndir'),
                  icon: const Icon(Icons.download_rounded, size: 22),
                  onPressed: () => _startDownload(reciterId, surah),
                ),
              if (_busyKey != QuranDownloadLock.keyFor(reciterId, surah))
                IconButton(
                  key: ValueKey('menu-surah-$reciterId-$surah'),
                  tooltip: tr('خيارات', 'Options', 'Seçenekler'),
                  icon: const Icon(Icons.more_vert_rounded, size: 20),
                  onPressed: () => _showSurahMenu(reciterId, surah),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
