import 'package:flutter/material.dart';

import '../data/azkar_data.dart';

/// شاشة «المفضلة» الحقيقية (F11): تعرض الأذكار المحفوظة فعلًا من نفس مصدر
/// حالة التطبيق، وتسمح بإزالة التفضيل، وتعيد البناء من المصدر بعد كل تغيير.
///
/// لا تنسخ البيانات ولا تعيد تهيئتها: تقرأ عبر [itemsProvider] وتمرّر التغيير
/// إلى [onRemoveFavorite] الذي يحفظه التطبيق في مكانه المعتاد.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    required this.itemsProvider,
    required this.onRemoveFavorite,
    this.lang = 'ar',
    this.isDarkMode = true,
    this.fontScale = 1.0,
    this.fontFamily,
  });

  /// مصدر المفضلة الحالي (كائنات الحالة نفسها، ليست نسخة).
  final List<ZikrItem> Function() itemsProvider;

  /// إزالة تفضيل عنصر + حفظ الحالة فورًا (ينفّذه التطبيق، وينتظر الكتابة).
  /// `false` = فشل الحفظ: لا تُعتبر الإزالة ناجحة ويبقى العنصر ظاهرًا.
  final Future<bool> Function(ZikrItem item) onRemoveFavorite;

  final String lang;
  final bool isDarkMode;
  final double fontScale;
  final String? fontFamily;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  /// عناصر جارٍ إزالتها وحفظها — تُعطَّل أزرارها حتى ينتهي الحفظ.
  final Set<int> _savingIds = <int>{};

  String _t(String ar, String en, String tr) {
    switch (widget.lang) {
      case 'en':
        return en;
      case 'tr':
        return tr;
      default:
        return ar;
    }
  }

  Future<void> _remove(ZikrItem item) async {
    if (_savingIds.contains(item.id)) return;
    setState(() => _savingIds.add(item.id));

    bool ok = false;
    try {
      // لا تُعتبر الإزالة منتهية قبل اكتمال الكتابة في التخزين.
      ok = await widget.onRemoveFavorite(item);
    } catch (_) {
      ok = false;
    } finally {
      if (mounted) {
        setState(() => _savingIds.remove(item.id));
      } else {
        _savingIds.remove(item.id);
      }
    }

    if (!ok && mounted) {
      // فشل الحفظ: العنصر يبقى في القائمة، ونُبلغ المستخدم صراحةً.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t(
            'تعذّر حفظ التغيير — بقيت الذكر مفضلة. حاول مرة أخرى.',
            'Could not save — the zikr stays a favorite. Please try again.',
            'Kaydedilemedi — zikir favori olarak kaldı. Tekrar deneyin.',
          )),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.isDarkMode;
    final Color bg = dark ? const Color(0xFF0B1220) : const Color(0xFFF7F9FC);
    final Color card = dark ? const Color(0xFF111C2E) : Colors.white;
    final Color border =
        dark ? const Color(0xFF23324A) : const Color(0xFFE2E8F0);
    final Color text = dark ? Colors.white : const Color(0xFF0F172A);
    final Color dim = dark ? Colors.white70 : const Color(0xFF475569);
    const Color accent = Color(0xFF38BDF8);

    final List<ZikrItem> favorites = widget.itemsProvider();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: text,
        title: Text(_t('المفضلة', 'Favorites', 'Favoriler')),
      ),
      body: favorites.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.star_rounded, size: 48, color: accent),
                    const SizedBox(height: 12),
                    Text(
                      _t('لا توجد أذكار مفضلة بعد', 'No favorites yet',
                          'Henüz favori yok'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15 * widget.fontScale, color: text),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _t('اضغط النجمة بجانب أي ذكر لإضافته هنا.',
                          'Tap the star next to any zikr to add it here.',
                          'Buraya eklemek için bir zikrin yanındaki yıldıza dokunun.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 13 * widget.fontScale, color: dim),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (BuildContext context, int index) {
                final ZikrItem item = favorites[index];
                final bool isArabic = widget.lang == 'ar';
                final String body = widget.lang == 'tr'
                    ? item.turkishText
                    : (widget.lang == 'en' ? item.englishText : item.text);
                return Container(
                  key: ValueKey<String>('favorite-${item.id}'),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              item.categoryForLang(widget.lang),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: accent,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: _t('إزالة من المفضلة',
                                'Remove from favorites', 'Favorilerden çıkar'),
                            onPressed: _savingIds.contains(item.id)
                                ? null
                                : () => _remove(item),
                            icon: _savingIds.contains(item.id)
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.star_rounded,
                                    size: 22, color: accent),
                          ),
                        ],
                      ),
                      Text(
                        body,
                        style: TextStyle(
                          fontFamily: isArabic ? widget.fontFamily : null,
                          fontSize: 15 * widget.fontScale,
                          height: 1.8,
                          color: text,
                        ),
                      ),
                      if (item.source.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          item.source,
                          style: TextStyle(
                              fontSize: 12 * widget.fontScale, color: dim),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}
