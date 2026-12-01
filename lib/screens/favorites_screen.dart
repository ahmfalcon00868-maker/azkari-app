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
  });

  /// مصدر المفضلة الحالي (كائنات الحالة نفسها، ليست نسخة).
  final List<ZikrItem> Function() itemsProvider;

  /// إزالة تفضيل عنصر + حفظ الحالة (ينفّذه التطبيق).
  final void Function(ZikrItem item) onRemoveFavorite;

  final String lang;
  final bool isDarkMode;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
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
                      style: TextStyle(fontSize: 15, color: text),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _t('اضغط النجمة بجانب أي ذكر لإضافته هنا.',
                          'Tap the star next to any zikr to add it here.',
                          'Buraya eklemek için bir zikrin yanındaki yıldıza dokunun.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: dim),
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
                return Container(
                  key: ValueKey<String>('favorite-${item.id}'),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.text,
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.7,
                                color: text,
                              ),
                            ),
                            if (item.source.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 6),
                              Text(
                                item.source,
                                style: TextStyle(fontSize: 12, color: dim),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: _t('إزالة من المفضلة', 'Remove from favorites',
                            'Favorilerden çıkar'),
                        onPressed: () {
                          widget.onRemoveFavorite(item);
                          setState(() {});
                        },
                        icon: const Icon(Icons.star_rounded,
                            size: 22, color: accent),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
