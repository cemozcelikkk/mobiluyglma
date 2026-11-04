import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Kişinin ağ üzerindeki profil fotoğrafını dairesel olarak gösterir.
/// URL boşsa veya fotoğraf yüklenemezse (internet hatası / kırık link)
/// otomatik olarak kişinin baş harflerinden oluşan kurumsal bir avatar üretir.
class PersonAvatar extends StatelessWidget {
  final String fullName;
  final String photoUrl;
  final double radius;

  const PersonAvatar({
    super.key,
    required this.fullName,
    required this.photoUrl,
    this.radius = 26,
  });

  String _computeInitials() {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return _upperFirst(parts.first);
    return '${_upperFirst(parts.first)}${_upperFirst(parts.last)}';
  }

  String _upperFirst(String word) {
    if (word.isEmpty) return '';
    final ch = word.substring(0, 1);
    if (ch == 'i') return 'İ';
    if (ch == 'ı') return 'I';
    return ch.toUpperCase();
  }

  Widget _buildInitialsFallback(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppTheme.royalBlue.withValues(alpha: 0.25)
        : AppTheme.navyPrimary.withValues(alpha: 0.10);
    final textColor = isDark ? AppTheme.skyAccent : AppTheme.navyPrimary;

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          width: 1.2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _computeInitials(),
        style: TextStyle(
          color: textColor,
          fontSize: radius * 0.72,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = photoUrl.trim();
    if (trimmedUrl.isEmpty) {
      return _buildInitialsFallback(context);
    }

    return ClipOval(
      child: SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: Image.network(
          trimmedUrl,
          fit: BoxFit.cover,
          // Görsel yüklenirken hafif bir arka plan ve yükleme halkası gösterilir
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Stack(
              alignment: Alignment.center,
              children: [
                _buildInitialsFallback(context),
                SizedBox(
                  width: radius * 0.8,
                  height: radius * 0.8,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            );
          },
          // Görsel yüklenemezse kırık ikon yerine baş harf avatarına geçilir
          errorBuilder: (context, error, stackTrace) {
            return _buildInitialsFallback(context);
          },
        ),
      ),
    );
  }
}
