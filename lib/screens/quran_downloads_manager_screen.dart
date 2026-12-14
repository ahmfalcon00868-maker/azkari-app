import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/quran_download_index.dart';
import '../services/quran_download_progress.dart';
import 'quran_screen.dart' show kReciters, QuranDataRepository;

/// إدارة تنزيلات القرآن: ماذا يوجد على الجهاز، وبكم، وحذف سورة بعينها.
///
/// قواعد هذا الشاشة:
/// - الحالة من الملفات الفعلية (نفس فهرس التنزيلات المستخدم في المشغّل).
/// - الحذف بطلب صريح + تأكيد، ولملفات (قارئ + سورة) واحدة فقط.
/// - لا حذف تلقائي، ولا مساس بأي تنزيل آخر.
/// - بعد الحذف يُعاد المسح فورًا، فتُحدَّث الشارات والترتيب في المشغّل.
class QuranDownloadsManagerScreen extends StatefulWidget {
  const QuranDownloadsManagerScreen({
    super.key,
    required this.prefs,
    required this.appLang,
    this.isDarkMode = true,
    this.onChanged,
  });

  final SharedPreferences prefs;
  final String appLang;
  final bool isDarkMode;
  final VoidCallback? onChanged;

  @override
  State<QuranDownloadsManagerScreen> createState() =>
      _QuranDownloadsManagerScreenState();
}

class _QuranDownloadsManagerScreenState
    extends State<QuranDownloadsManagerScreen> {
  bool _loading = true;
  QuranDownloadIndex? _index;
  String? _busyKey;

  String tr(String ar, String en, [String? trText]) {
    if (widget.appLang == 'tr') return trText ?? en;
    if (widget.appLang == 'en') return en;
    return ar;
  }

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      await QuranDataRepository.ensureLoaded();
    } catch (_) {
      // بلا أصول محمّلة نعرض «سورة N» فقط؛ لا نُسقط الشاشة.
    }
    await _reload();
  }

  Future<void> _reload() async {
    if (mounted) setState(() => _loading = true);
    QuranDownloadIndex index;
    try {
      final dir = await getApplicationDocumentsDirectory();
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
      if (r.id == id) {
        return widget.appLang == 'ar' ? r.nameAr : r.nameEn;
      }
    }
    return id;
  }

  String _surahName(int number) {
    final list = QuranDataRepository.surahs;
    if (number >= 1 && number <= list.length) {
      final name = (list[number - 1]['name'] ?? '').toString();
      if (name.isNotEmpty) return name;
    }
    return tr('سورة $number', 'Surah $number', 'Sure $number');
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

    final key = QuranDownloadLock.keyFor(reciterId, surah);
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
    await _reload();
    if (mounted) setState(() => _busyKey = null);
    widget.onChanged?.call();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          report.failedFiles > 0
              ? tr(
                  'تعذّر حذف بعض الملفات. أعد المحاولة.',
                  'Some files could not be deleted. Try again.',
                  'Bazı dosyalar silinemedi. Tekrar deneyin.',
                )
              : tr(
                  'تم حذف ${report.deletedFiles} ملفًا (${formatBytes(report.freedBytes)}).',
                  'Deleted ${report.deletedFiles} files (${formatBytes(report.freedBytes)}).',
                  '${report.deletedFiles} dosya silindi (${formatBytes(report.freedBytes)}).',
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('إدارة التنزيلات', 'Manage downloads', 'İndirmeleri yönet')),
        actions: [
          IconButton(
            tooltip: tr('تحديث', 'Refresh', 'Yenile'),
            onPressed: _loading ? null : _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final index = _index ?? QuranDownloadIndex.empty(kQuranAyahCounts);
    final recitersWithDownloads = index.recitersWithDownloads.toList()
      ..sort((a, b) => (index.coverageOf(b)?.totalBytes ?? 0)
          .compareTo(index.coverageOf(a)?.totalBytes ?? 0));

    if (recitersWithDownloads.isEmpty) {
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

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: recitersWithDownloads.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final reciterId = recitersWithDownloads[i];
        final coverage = index.coverageOf(reciterId);
        final surahs = (coverage?.surahsWithFiles.toList() ?? <int>[])..sort();
        return ExpansionTile(
          leading: const Icon(Icons.person_rounded, color: Color(0xFF38BDF8)),
          title: Text(
            _reciterName(reciterId),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            tr(
              '${coverage?.completeSurahCount ?? 0} سورة مكتملة • ${formatBytes(coverage?.totalBytes ?? 0)}',
              '${coverage?.completeSurahCount ?? 0} complete • ${formatBytes(coverage?.totalBytes ?? 0)}',
              '${coverage?.completeSurahCount ?? 0} tamam • ${formatBytes(coverage?.totalBytes ?? 0)}',
            ),
            style: const TextStyle(fontSize: 12),
          ),
          children: [
            for (final surah in surahs)
              _surahRow(reciterId, surah, coverage!.hasSurah(surah),
                  coverage.bytesFor(surah)),
          ],
        );
      },
    );
  }

  Widget _surahRow(String reciterId, int surah, bool complete, int bytes) {
    final key = QuranDownloadLock.keyFor(reciterId, surah);
    final busy = _busyKey == key;
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 24, right: 8),
      title: Text('$surah • ${_surahName(surah)}', style: const TextStyle(fontSize: 13.5)),
      subtitle: Text(
        '${formatBytes(bytes)} • ${complete ? tr('مكتملة ✓', 'Complete ✓', 'Tamam ✓') : tr('ناقصة (ملفات ناسخة)', 'Incomplete', 'Eksik')}',
        style: TextStyle(
          fontSize: 11.5,
          color: complete ? Colors.green : Colors.orangeAccent,
        ),
      ),
      trailing: busy
          ? const SizedBox(
              width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : IconButton(
              key: ValueKey('delete-surah-$reciterId-$surah'),
              tooltip: tr('حذف هذه السورة', 'Delete this surah', 'Bu sureyi sil'),
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              onPressed: () => _deleteSurah(reciterId, surah),
            ),
    );
  }
}
