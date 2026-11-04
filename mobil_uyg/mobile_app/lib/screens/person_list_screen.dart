import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/person.dart';
import '../widgets/person_card.dart';

/// A) Kişi Merkezi (Ana Sayfa) Ekranı.
/// Üst özet başlığı, toplam kişi sayısı, arama alanı, departman filtreleri
/// ve kaydırılabilir kişi listesini barındırır.
class PersonListScreen extends StatefulWidget {
  final List<Person> persons;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final ValueChanged<Person> onPersonTap;

  const PersonListScreen({
    super.key,
    required this.persons,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
    required this.onPersonTap,
  });

  @override
  State<PersonListScreen> createState() => _PersonListScreenState();
}

class _PersonListScreenState extends State<PersonListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedDepartment = 'Tümü';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Mevcut kişi listesinden benzersiz departman isimlerini çıkarır.
  List<String> _buildDepartmentOptions() {
    final unique = widget.persons
        .map((p) => p.department.trim())
        .where((d) => d.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['Tümü', ...unique];
  }

  /// Arama metnine ve seçili departmana göre listeyi filtreler.
  List<Person> _computeFilteredPersons() {
    final query = _searchQuery.trim().toLowerCase();

    return widget.persons.where((person) {
      final matchesDepartment =
          _selectedDepartment == 'Tümü' || person.department == _selectedDepartment;

      if (!matchesDepartment) return false;
      if (query.isEmpty) return true;

      return person.fullName.toLowerCase().contains(query) ||
          person.department.toLowerCase().contains(query) ||
          person.email.toLowerCase().contains(query) ||
          person.phone.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (widget.isLoading && widget.persons.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Kişi rehberi sunucudan yükleniyor...'),
          ],
        ),
      );
    }

    if (widget.errorMessage != null && widget.persons.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 52, color: AppTheme.dangerRed),
              const SizedBox(height: 14),
              Text(
                'Bağlantı Hatası',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                widget.errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: widget.onRefresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Yeniden Bağlan'),
              ),
            ],
          ),
        ),
      );
    }

    final departmentOptions = _buildDepartmentOptions();
    if (!departmentOptions.contains(_selectedDepartment)) {
      _selectedDepartment = 'Tümü';
    }
    final filteredPersons = _computeFilteredPersons();

    return Column(
      children: [
        // Üst Kurumsal Özet ve Arama Paneli
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(
              bottom: BorderSide(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Üst Başlık ve Toplam Kişi Sayısı Rozeti
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kurumsal Kişi Merkezi',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Aktif çalışan kayıtları ve birim rehberi',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? const Color(0xFF8CA8A4) : const Color(0xFF5A7671),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.royalBlue.withValues(alpha: isDark ? 0.24 : 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 16,
                          color: isDark ? AppTheme.skyAccent : AppTheme.royalBlue,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Toplam: ${widget.persons.length}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isDark ? AppTheme.skyAccent : AppTheme.royalBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Arama Kutusu
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Ad soyad, departman veya telefon ara...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Aramayı Temizle',
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),

              // Departman Filtre Çipleri
              if (departmentOptions.length > 1) ...[
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: departmentOptions.map((dept) {
                      final isSelected = _selectedDepartment == dept;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(dept, style: const TextStyle(fontSize: 12.5)),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedDepartment = dept;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Kişi Listesi veya Boş Liste Görünümü
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: filteredPersons.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(32),
                    children: [
                      const SizedBox(height: 40),
                      Icon(
                        widget.persons.isEmpty
                            ? Icons.person_off_outlined
                            : Icons.manage_search_rounded,
                        size: 54,
                        color: const Color(0xFF8CA8A4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.persons.isEmpty
                            ? 'Henüz Kayıtlı Kişi Yok'
                            : 'Eşleşen Kayıt Bulunamadı',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.persons.isEmpty
                            ? 'Sağ alttaki + butonunu kullanarak ilk çalışan kaydını oluşturabilirsiniz.'
                            : 'Arama metnini veya departman filtresini değiştirerek tekrar deneyin.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF5A7671),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                    itemCount: filteredPersons.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final person = filteredPersons[index];
                      return PersonCard(
                        person: person,
                        onTap: () => widget.onPersonTap(person),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
