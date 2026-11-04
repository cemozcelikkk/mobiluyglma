import 'package:flutter/material.dart';

import '../models/person.dart';
import '../services/person_api_service.dart';
import '../utils/validators.dart';
import '../widgets/person_avatar.dart';

/// Yeni kişi kaydı oluşturan ve POST /api/persons isteği gönderen form ekranı.
class PersonCreateScreen extends StatefulWidget {
  final PersonApiService? apiService;

  const PersonCreateScreen({super.key, this.apiService});

  @override
  State<PersonCreateScreen> createState() => _PersonCreateScreenState();
}

class _PersonCreateScreenState extends State<PersonCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  late final PersonApiService _apiService;

  final _fullNameController = TextEditingController();
  final _departmentController = TextEditingController();
  final _photoUrlController = TextEditingController();
  final _birthPlaceController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isSaving = false;

  static const List<String> _suggestedDepartments = [
    'Dijital Dönüşüm Ofisi',
    'Bilgi Güvenliği ve Uyum',
    'Sunucu ve Platform Yönetimi',
    'İş Zekası ve Raporlama',
    'Mobil ve Web Yazılım',
    'Ağ Altyapısı ve Telekom',
    'Müşteri Deneyimi ve Destek',
    'Yazılım Test ve Doğrulama',
  ];

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PersonApiService();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _departmentController.dispose();
    _photoUrlController.dispose();
    _birthPlaceController.dispose();
    _birthDateController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Takvim penceresi açarak doğum tarihini YYYY-AA-GG formatında seçtirir.
  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_birthDateController.text) ?? DateTime(1995, 1, 1);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? DateTime(1995, 1, 1) : initial,
      firstDate: DateTime(1920, 1, 1),
      lastDate: now,
      helpText: 'Doğum Tarihi Seçin',
      cancelText: 'İptal',
      confirmText: 'Seç',
    );

    if (picked != null) {
      final year = picked.year.toString().padLeft(4, '0');
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      setState(() {
        _birthDateController.text = '$year-$month-$day';
      });
    }
  }

  /// Formu doğrular ve geçerliyse POST /api/persons isteğini gönderir.
  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final newPerson = Person(
      fullName: _fullNameController.text,
      department: _departmentController.text,
      photoUrl: _photoUrlController.text,
      birthPlace: _birthPlaceController.text,
      birthDate: _birthDateController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );

    try {
      await _apiService.createPerson(newPerson);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yeni kişi kaydı başarıyla oluşturuldu.')),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Kişi Oluştur'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Üstte canlı profil avatarı önizlemesi
                Center(
                  child: Column(
                    children: [
                      PersonAvatar(
                        fullName: _fullNameController.text.isEmpty
                            ? 'Yeni Kişi'
                            : _fullNameController.text,
                        photoUrl: _photoUrlController.text,
                        radius: 38,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Profil Önizlemesi',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                TextFormField(
                  controller: _fullNameController,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  validator: PersonValidators.validateFullName,
                  decoration: const InputDecoration(
                    labelText: 'Ad Soyad *',
                    hintText: 'Örn: Kaan Yılmazer',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _departmentController,
                  textInputAction: TextInputAction.next,
                  validator: PersonValidators.validateDepartment,
                  decoration: const InputDecoration(
                    labelText: 'Departman *',
                    hintText: 'Örn: Sunucu ve Platform Yönetimi',
                    prefixIcon: Icon(Icons.apartment_rounded),
                  ),
                ),
                const SizedBox(height: 8),

                // Hızlı departman seçimi çipleri
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _suggestedDepartments.map((dept) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(dept, style: const TextStyle(fontSize: 12)),
                          onPressed: () {
                            setState(() {
                              _departmentController.text = dept;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _birthPlaceController,
                  textInputAction: TextInputAction.next,
                  validator: PersonValidators.validateBirthPlace,
                  decoration: const InputDecoration(
                    labelText: 'Doğum Yeri *',
                    hintText: 'Örn: Eskişehir',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _birthDateController,
                  validator: PersonValidators.validateBirthDate,
                  keyboardType: TextInputType.datetime,
                  decoration: InputDecoration(
                    labelText: 'Doğum Tarihi (YYYY-AA-GG) *',
                    hintText: 'Örn: 1994-04-12',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    suffixIcon: IconButton(
                      tooltip: 'Takvimden Seç',
                      onPressed: _pickBirthDate,
                      icon: const Icon(Icons.date_range_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: PersonValidators.validateEmail,
                  decoration: const InputDecoration(
                    labelText: 'Kurumsal E-posta *',
                    hintText: 'Örn: kaan.ozkanat@itsm-kurumsal.local',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: PersonValidators.validatePhone,
                  decoration: const InputDecoration(
                    labelText: 'Telefon Numarası *',
                    hintText: 'Örn: +90 532 418 27 14',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _photoUrlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                  validator: PersonValidators.validatePhotoUrl,
                  decoration: const InputDecoration(
                    labelText: 'Profil Fotoğrafı URL (İsteğe Bağlı)',
                    hintText: 'Boş bırakılırsa baş harf avatarı gösterilir',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _submitForm,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      _isSaving ? 'Kaydediliyor...' : 'Kişiyi Kaydet',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
}
