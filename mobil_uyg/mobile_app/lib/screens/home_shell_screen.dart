import 'package:flutter/material.dart';

import '../models/person.dart';
import '../services/person_api_service.dart';
import 'overview_screen.dart';
import 'person_create_screen.dart';
import 'person_detail_screen.dart';
import 'person_list_screen.dart';

/// Uygulamanın ana çerçevesi (Kişi Merkezi ve Genel Bakış sekmelerini yönetir).
/// Durum yönetimi yalnızca başlangıç seviyesine uygun `setState` ile yapılır.
class HomeShellScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final PersonApiService? apiService;

  const HomeShellScreen({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    this.apiService,
  });

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  late final PersonApiService _apiService;

  int _selectedTabIndex = 0;
  List<Person> _persons = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PersonApiService();
    _fetchPersons();
  }

  /// GET /api/persons isteği ile kişi listesini sunucudan çeker ve ekranı günceller.
  Future<void> _fetchPersons() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _apiService.getPersons();
      if (!mounted) return;
      setState(() {
        _persons = list;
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

  /// Sağ alttaki + (FAB) butonuna basıldığında Kişi Oluştur ekranını açar.
  Future<void> _openCreateScreen() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PersonCreateScreen(apiService: _apiService),
      ),
    );

    if (created == true) {
      await _fetchPersons();
    }
  }

  /// Listeden bir kişiye tıklandığında kişinin ID'si ile Profil Kartı ekranını açar.
  Future<void> _openDetailScreen(Person person) async {
    if (person.id == null) return;

    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PersonDetailScreen(
          personId: person.id!,
          apiService: _apiService,
        ),
      ),
    );

    // Detay ekranında silme veya güncelleme yapıldıysa listeyi tazele
    if (changed == true) {
      await _fetchPersons();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = widget.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'ITSM',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _selectedTabIndex == 0 ? 'Kişi Yönetimi' : 'Genel Bakış',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Verileri Yenile',
            onPressed: _isLoading ? null : _fetchPersons,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: isDarkMode ? 'Açık Temaya Geç' : 'Koyu Temaya Geç',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: _selectedTabIndex == 0
          ? PersonListScreen(
              persons: _persons,
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              onRefresh: _fetchPersons,
              onPersonTap: _openDetailScreen,
            )
          : OverviewScreen(
              persons: _persons,
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              onRefresh: _fetchPersons,
            ),
      // Sağ alt köşede sabit + simgeli Floating Action Button (Yönerge zorunluluğu)
      floatingActionButton: _selectedTabIndex == 0
          ? FloatingActionButton(
              tooltip: 'Yeni Kişi Ekle',
              onPressed: _openCreateScreen,
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_alt_rounded),
            label: 'Kişi Merkezi',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Genel Bakış',
          ),
        ],
      ),
    );
  }
}
