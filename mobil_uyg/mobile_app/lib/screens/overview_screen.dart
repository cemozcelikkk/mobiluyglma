import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/person.dart';

/// F) Genel Bakış Ekranı.
/// Sunucudan çekilen gerçek kişi verileri üzerinden toplam çalışan sayısını,
/// departman çeşitliliğini ve birim bazlı dağılım oranlarını hesaplar.
class OverviewScreen extends StatelessWidget {
  final List<Person> persons;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;

  const OverviewScreen({
    super.key,
    required this.persons,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
  });

  /// Departmanlara göre kişi sayılarını hesaplar ve çoktan aza sıralar.
  List<MapEntry<String, int>> _calculateDepartmentDistribution() {
    final counts = <String, int>{};
    for (final person in persons) {
      final dept = person.department.trim().isEmpty
          ? 'Belirtilmemiş'
          : person.department.trim();
      counts[dept] = (counts[dept] ?? 0) + 1;
    }

    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (isLoading && persons.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && persons.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bar_chart_rounded, size: 48, color: AppTheme.dangerRed),
              const SizedBox(height: 12),
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Yeniden Yükle'),
              ),
            ],
          ),
        ),
      );
    }

    final distribution = _calculateDepartmentDistribution();
    final totalCount = persons.length;
    final departmentCount = distribution.length;
    final largestDepartment =
        distribution.isEmpty ? '-' : '${distribution.first.key} (${distribution.first.value})';

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Kurumsal Organizasyon Özeti',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'API üzerinden alınan canlı kayıtlarla hesaplanan personel istatistikleri',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? const Color(0xFF8CA8A4) : const Color(0xFF5A7671),
            ),
          ),
          const SizedBox(height: 16),

          // Üst Özet Metrik Kartları (Küçük ekranlara uyumlu esnek satır)
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.badge_outlined,
                  title: 'Toplam Kişi',
                  value: '$totalCount',
                  accentColor: AppTheme.royalBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  icon: Icons.domain_rounded,
                  title: 'Aktif Departman',
                  value: '$departmentCount',
                  accentColor: const Color(0xFFB45309),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _MetricCard(
            icon: Icons.workspace_premium_outlined,
            title: 'En Yoğun Departman',
            value: largestDepartment,
            accentColor: AppTheme.navyPrimary,
          ),
          const SizedBox(height: 22),

          Text(
            'DEPARTMAN DAĞILIMI',
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF8CA8A4) : const Color(0xFF5A7671),
            ),
          ),
          const SizedBox(height: 10),

          if (distribution.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'İstatistik hesaplamak için henüz kayıtlı kişi bulunmuyor.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: distribution.map((entry) {
                    final ratio = totalCount == 0 ? 0.0 : entry.value / totalCount;
                    final percentage = (ratio * 100).toStringAsFixed(0);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${entry.value} kişi (%$percentage)',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? AppTheme.skyAccent : AppTheme.royalBlue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              backgroundColor: isDark
                                  ? const Color(0xFF1B3B3B)
                                  : const Color(0xFFD9E8E5),
                              color: isDark ? AppTheme.skyAccent : AppTheme.royalBlue,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accentColor;

  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final displayColor = isDark ? AppTheme.skyAccent : accentColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: displayColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: displayColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? const Color(0xFF8CA8A4) : const Color(0xFF5A7671),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
