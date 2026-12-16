import 'package:flutter/material.dart';

/// زر النجمة (تفضيل) مع وصف دلالي يوضّح الحالة (F12).
///
/// الوصف يتغيّر مع الحالة: «إضافة إلى المفضلة» عند عدم التفضيل،
/// و«إزالة من المفضلة» عند التفضيل، ويُقرأ من شجرة الوصول (uiautomator).
///
/// عقدة الوصول واحدة فقط: الزر نفسه مستثنى من شجرة الدلالات (`ExcludeSemantics`)
/// ويُوصف عبر `Semantics` الخارجي مع `toggled`، حتى لا يتكرر الوصف مرتين.
class FavoriteStarButton extends StatelessWidget {
  const FavoriteStarButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    required this.addLabel,
    required this.removeLabel,
    this.size = 22,
    this.color,
    this.visualDensity = VisualDensity.compact,
  });

  final bool isFavorite;
  final VoidCallback onPressed;
  final String addLabel;
  final String removeLabel;
  final double size;
  final Color? color;
  final VisualDensity visualDensity;

  /// الوصف الحالي حسب الحالة (إضافة/إزالة).
  String get currentLabel => isFavorite ? removeLabel : addLabel;

  @override
  Widget build(BuildContext context) {
    final String label = currentLabel;
    final Color iconColor = color ?? Theme.of(context).colorScheme.primary;
    return Semantics(
      container: true,
      button: true,
      toggled: isFavorite,
      label: label,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: IconButton(
            visualDensity: visualDensity,
            tooltip: null,
            onPressed: onPressed,
            icon: Icon(
              isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              size: size,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}
