/// Kişi oluşturma ve güncelleme formlarında kullanılan doğrulama (validation) kuralları.
/// Fonksiyonlar geçerli değerde `null`, hatalı değerde ekranda gösterilecek Türkçe mesajı döner.
class PersonValidators {
  static String? validateFullName(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Ad Soyad alanı zorunludur.';
    }
    if (text.length < 3) {
      return 'Ad Soyad en az 3 karakter olmalıdır.';
    }
    return null;
  }

  static String? validateDepartment(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Departman alanı zorunludur.';
    }
    if (text.length < 2) {
      return 'Departman adı en az 2 karakter olmalıdır.';
    }
    return null;
  }

  static String? validateBirthPlace(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Doğum yeri alanı zorunludur.';
    }
    if (text.length < 2) {
      return 'Doğum yeri en az 2 karakter olmalıdır.';
    }
    return null;
  }

  static String? validateBirthDate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Doğum tarihi alanı zorunludur.';
    }

    final regex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!regex.hasMatch(text)) {
      return 'Tarih YYYY-AA-GG formatında olmalıdır (Örn: 1995-08-24).';
    }

    final parsed = DateTime.tryParse(text);
    if (parsed == null) {
      return 'Geçerli bir takvim tarihi giriniz.';
    }

    final now = DateTime.now();
    if (parsed.isAfter(DateTime(now.year, now.month, now.day))) {
      return 'Doğum tarihi bugünden ileri bir tarih olamaz.';
    }
    if (parsed.year < 1920) {
      return 'Doğum yılı 1920 ve sonrası olmalıdır.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'E-posta alanı zorunludur.';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(text)) {
      return 'Geçerli bir e-posta adresi giriniz (Örn: ad.soyad@sirket.com).';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Telefon numarası zorunludur.';
    }

    final allowedChars = RegExp(r'^[0-9+\s()-]+$');
    if (!allowedChars.hasMatch(text)) {
      return 'Telefon yalnızca rakam, +, boşluk ve parantez içerebilir.';
    }

    final digitsOnly = text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Telefon numarası 10 ile 15 rakam arasında olmalıdır.';
    }
    return null;
  }

  static String? validatePhotoUrl(String? value) {
    final text = (value ?? '').trim();
    // Fotoğraf URL alanı boş bırakılabilir; boşsa baş harflerden avatar üretilir.
    if (text.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(text);
    if (uri == null || (!uri.isScheme('http') && !uri.isScheme('https')) || uri.host.isEmpty) {
      return 'Geçerli bir http:// veya https:// görsel bağlantısı giriniz.';
    }
    return null;
  }
}
