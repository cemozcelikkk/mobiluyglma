import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_theme.dart';
import '../models/person.dart';
import '../services/person_api_service.dart';
import '../widgets/delete_confirm_dialog.dart';
import '../widgets/person_avatar.dart';
import 'person_edit_screen.dart';

/// Profil Kartı (Kişi Detay) Ekranı.
/// Kişinin benzersiz ID'si üzerinden GET /api/persons/{id} isteği atarak detayları çeker.
/// E-posta ve telefon tıklanabilir; en altta sabit Düzenle ve Kişiyi Sil butonları bulunur.
class PersonDetailScreen extends StatefulWidget {
  final int personId;
  final PersonApiService? apiService;

  const PersonDetailScreen({
    super.key,
    required this.personId,
    this.apiService,
  });

  @override
  State<PersonDetailScreen> createState() => _PersonDetailScreenState();
}

class _PersonDetailScreenState extends State<PersonDetailScreen> {
  late final PersonApiService _apiService;

  Person? _person;
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _errorMessage;

  /// Bu ekranda güncelleme yapıldıysa ana listeye dönüldüğünde yenileme tetiklemek için tutulur.
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PersonApiService();
    _loadPersonDetail();
  }

  /// GET /api/persons/{id} isteği ile tekil kişi verisini sunucudan getirir.
  Future<void> _loadPersonDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await _apiService.getPersonById(widget.personId);
      if (!mounted) return;
      setState(() {
        _person = fetched;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  /// Telefon uygulamasını `tel:` şeması ile açar.
  Future<void> _launchPhoneCall(String phone) async {
    final sanitizedPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri(scheme: 'tel', path: sanitizedPhone);

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bu cihazda telefon arama uygulaması açılamadı ($phone).')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Telefon araması başlatılamadı: $phone')),
      );
    }
  }

  /// E-posta uygulamasını `mailto:` şeması ile açar.
  Future<void> _launchEmail(String email) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email.trim(),
      queryParameters: {'subject': 'ITSM Kurumsal İletişim'},
    );

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bu cihazda e-posta uygulaması bulunamadı ($email).')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('E-posta uygulaması açılamadı: $email')),
      );
    }
  }

  /// Bilgi Güncelle ekranını açar; kayıt güncellenirse detay verisini yeniden çeker.
  Future<void> _openEditScreen() async {
    if (_person == null) return;

    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PersonEditScreen(
          person: _person!,
          apiService: _apiService,
        ),
      ),
    );

    if (updated == true) {
      _hasChanges = true;
      await _loadPersonDetail();
    }
  }

  /// Silme onayı alır; onaylanırsa DELETE /api/persons/{id} gönderip listeye döner.
  Future<void> _confirmAndDelete() async {
    if (_person == null || _isDeleting) return;

    final confirmed = await showDeleteConfirmDialog(
      context: context,
      fullName: _person!.fullName,
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _apiService.deletePerson(widget.personId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_person!.fullName} kaydı silindi.')),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  String _formatDateForDisplay(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length == 3) {
      return '${parts[2]}.${parts[1]}.${parts[0]} ($isoDate)';
    }
    return isoDate;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop(result ?? _hasChanges);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profil Kartı'),
          actions: [
            IconButton(
              tooltip: 'Yenile',
              onPressed: _isLoading ? null : _loadPersonDetail,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _buildBody(theme, isDark),
        bottomNavigationBar: _person == null
            ? null
            : SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    border: Border(
                      top: BorderSide(
                        color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.royalBlue,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _isDeleting ? null : _openEditScreen,
                            icon: const Icon(Icons.edit_outlined, size: 19),
                            label: const Text(
                              'Düzenle',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.dangerRed,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _isDeleting ? null : _confirmAndDelete,
                            icon: _isDeleting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.delete_outline_rounded, size: 19),
                            label: Text(
                              _isDeleting ? 'Siliniyor...' : 'Kişiyi Sil',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, bool isDark) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Profil bilgileri yükleniyor...'),
          ],
        ),
      );
    }

    if (_errorMessage != null || _person == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: AppTheme.dangerRed),
              const SizedBox(height: 12),
              Text(
                _errorMessage ?? 'Kişi bilgisi bulunamadı.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadPersonDetail,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    final person = _person!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Bölüm: Büyük Profil Fotoğrafı, Ad Soyad ve Departman Unvanı
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                children: [
                  PersonAvatar(
                    fullName: person.fullName,
                    photoUrl: person.photoUrl,
                    radius: 46,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    person.fullName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 21,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.royalBlue.withValues(alpha: isDark ? 0.22 : 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      person.department,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? AppTheme.skyAccent : AppTheme.royalBlue,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sicil / Kayıt ID: #${person.id}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? const Color(0xFF8CA8A4) : const Color(0xFF5A7671),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Alt Bölüm: Kişisel ve İletişim Bilgileri Kartları
          Text(
            'KİMLİK VE İLETİŞİM BİLGİLERİ',
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF8CA8A4) : const Color(0xFF5A7671),
            ),
          ),
          const SizedBox(height: 8),

          _InfoTileCard(
            icon: Icons.location_on_outlined,
            label: 'Doğum Yeri',
            value: person.birthPlace,
          ),
          const SizedBox(height: 10),

          _InfoTileCard(
            icon: Icons.cake_outlined,
            label: 'Doğum Tarihi',
            value: _formatDateForDisplay(person.birthDate),
          ),
          const SizedBox(height: 10),

          _InfoTileCard(
            icon: Icons.email_outlined,
            label: 'Kurumsal E-posta (E-posta göndermek için dokunun)',
            value: person.email,
            trailingIcon: Icons.open_in_new_rounded,
            isInteractive: true,
            onTap: () => _launchEmail(person.email),
          ),
          const SizedBox(height: 10),

          _InfoTileCard(
            icon: Icons.phone_in_talk_outlined,
            label: 'Telefon Numarası (Aramak için dokunun)',
            value: person.phone,
            trailingIcon: Icons.call_rounded,
            isInteractive: true,
            onTap: () => _launchPhoneCall(person.phone),
          ),
        ],
      ),
    );
  }
}

class _InfoTileCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final IconData? trailingIcon;
  final bool isInteractive;
  final VoidCallback? onTap;

  const _InfoTileCard({
    required this.icon,
    required this.label,
    required this.value,
    this.trailingIcon,
    this.isInteractive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppTheme.skyAccent : AppTheme.royalBlue;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 21, color: accentColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? const Color(0xFF8CA8A4) : const Color(0xFF5A7671),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isInteractive ? accentColor : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 19, color: accentColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
