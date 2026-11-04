import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Kişiyi silmeden önce kullanıcıdan açık onay alan diyalog penceresi.
/// Kullanıcı 'Kişiyi Sil' derse `true`, 'Vazgeç' derse `false` döner.
Future<bool> showDeleteConfirmDialog({
  required BuildContext context,
  required String fullName,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.dangerRed.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppTheme.dangerRed,
            size: 28,
          ),
        ),
        title: const Text(
          'Kişi Kaydını Sil',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: Text(
          '$fullName isimli çalışanın kaydı veritabanından kalıcı olarak silinecektir. '
          'Bu işlemi onaylıyor musunuz?',
          textAlign: TextAlign.center,
          style: const TextStyle(height: 1.45),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.delete_forever_rounded, size: 18),
            label: const Text('Kişiyi Sil'),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
