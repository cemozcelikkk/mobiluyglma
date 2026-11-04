/// Sunucudan gelen veya sunucuya gönderilecek bir Kişi kaydını temsil eden model sınıfı.
class Person {
  final int? id;
  final String fullName;
  final String department;
  final String photoUrl;
  final String birthPlace;
  final String birthDate;
  final String email;
  final String phone;

  const Person({
    this.id,
    required this.fullName,
    required this.department,
    required this.photoUrl,
    required this.birthPlace,
    required this.birthDate,
    required this.email,
    required this.phone,
  });

  /// API'den gelen JSON sözlüğünü (Map) Dart Person nesnesine dönüştürür (Deserialization).
  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'] as int?,
      fullName: (json['fullName'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      photoUrl: (json['photoUrl'] ?? '').toString(),
      birthPlace: (json['birthPlace'] ?? '').toString(),
      birthDate: (json['birthDate'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
    );
  }

  /// Dart Person nesnesini POST ve PUT isteklerinde gönderilecek JSON yapısına dönüştürür (Serialization).
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName.trim(),
      'department': department.trim(),
      'photoUrl': photoUrl.trim(),
      'birthPlace': birthPlace.trim(),
      'birthDate': birthDate.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
    };
  }

  /// Fotoğraf yüklenemediğinde veya boş olduğunda gösterilecek baş harfleri üretir.
  /// Örn: "Çetin Öztürkmen" -> "ÇÖ"
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.charactersFirstUpper;
    }
    return '${parts.first.charactersFirstUpper}${parts.last.charactersFirstUpper}';
  }
}

extension _FirstUpperExtension on String {
  String get charactersFirstUpper {
    if (isEmpty) return '';
    final first = substring(0, 1);
    // Türkçe İ / ı büyük harf dönüşüm uyumu
    if (first == 'i') return 'İ';
    if (first == 'ı') return 'I';
    return first.toUpperCase();
  }
}
