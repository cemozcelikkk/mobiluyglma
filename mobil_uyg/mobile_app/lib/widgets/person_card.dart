import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/person.dart';
import 'person_avatar.dart';

/// Kişi Merkezi (Ana Sayfa) listesindeki her bir satırı temsil eden kart bileşeni.
/// Solda dairesel profil fotoğrafı, yanında kalın Ad-Soyad ve altında Departman yer alır.
class PersonCard extends StatelessWidget {
  final Person person;
  final VoidCallback onTap;

  const PersonCard({super.key, required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // 1. Solda dairesel profil fotoğrafı (veya baş harf avatarı)
              PersonAvatar(
                fullName: person.fullName,
                photoUrl: person.photoUrl,
                radius: 25,
              ),
              const SizedBox(width: 14),

              // 2. Ortada kalın Ad-Soyad ve altında Departman bilgisi
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.apartment_rounded,
                          size: 14,
                          color: isDark
                              ? AppTheme.skyAccent
                              : AppTheme.royalBlue,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            person.department,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? const Color(0xFF8CA8A4)
                                  : const Color(0xFF3F5A56),
                              fontSize: 13.2,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark
                    ? const Color(0xFF5A7671)
                    : const Color(0xFF8CA8A4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
