import 'package:flutter/material.dart';

import '../models/person.dart';
import '../services/person_api_service.dart';
import '../utils/validators.dart';
import '../widgets/person_avatar.dart';

/// Mevcut kişi bilgilerini formda gösteren ve PUT /api/persons/{id} ile güncelleyen ekran.
class PersonEditScreen extends StatefulWidget {
  final Person person;
  final PersonApiService? apiService;

  const PersonEditScreen({
    super.key,
    required this.person,
    this.apiService,
  });

  @override
  State<PersonEditScreen> createState() => _PersonEditScreenState();
}

class _PersonEditScreenState extends State<PersonEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final PersonApiService _apiService;

  late final TextEditingController _fullNameController;
  late final TextEditingController _departmentController;
  late final TextEditingController _photoUrlController;
  late final TextEditingController _birthPlaceController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PersonApiService();

    // Mevcut kişi verilerini form kutularına dolduruyoruz
    _fullNameController = TextEditingController(text: widget.person.fullName);
    _departmentController = TextEditingController(text: widget.person.department);
    _photoUrlController = TextEditingController(text: widget.person.photoUrl);
    _birthPlaceController = TextEditingController(text: widget.person.birthPlace);
    _birthDateController = TextEditingController(text: widget.person.birthDate);
    _emailController = TextEditingController(text: widget.person.email);
    _phoneController = TextEditingController(text: widget.person.phone);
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

  /// Formu doğrular ve geçerliyse PUT /api/persons/{id} isteği ile kaydı günceller.
  Future<void> _submitUpdate() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    final updatedPerson = Person(
      id: widget.person.id,
      fullName: _fullNameController.text,
      department: _departmentController.text,
      photoUrl: _photoUrlController.text,
      birthPlace: _birthPlaceController.text,
      birthDate: _birthDateController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );

    try {
      await _apiService.updatePerson(widget.person.id!, updatedPerson);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kişi bilgileri başarıyla güncellendi.')),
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
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilgileri Güncelle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: PersonAvatar(
                    fullName: _fullNameController.text,
                    photoUrl: _photoUrlController.text,
                    radius: 38,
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
                    prefixIcon: Icon(Icons.apartment_rounded),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _birthPlaceController,
                  textInputAction: TextInputAction.next,
                  validator: PersonValidators.validateBirthPlace,
                  decoration: const InputDecoration(
                    labelText: 'Doğum Yeri *',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _birthDateController,
                  keyboardType: TextInputType.datetime,
                  validator: PersonValidators.validateBirthDate,
                  decoration: InputDecoration(
                    labelText: 'Doğum Tarihi (YYYY-AA-GG) *',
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
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _isUpdating ? null : _submitUpdate,
                    icon: _isUpdating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _isUpdating ? 'Güncelleniyor...' : 'Değişiklikleri Kaydet',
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
