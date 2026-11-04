"""
Person Serializer (serializers.py)
Python/Django model nesnelerini yönergedeki camelCase JSON şemasına dönüştürür
ve istemciden gelen verileri veritabanına yazmadan önce doğrular.
"""

import re
from datetime import date
from rest_framework import serializers
from .models import Person


class PersonSerializer(serializers.ModelSerializer):
    """
    Veritabanındaki snake_case alanları (full_name, photo_url vb.)
    REST API'nin beklediği camelCase JSON alanlarına (fullName, photoUrl vb.) bağlar.
    """

    id = serializers.IntegerField(read_only=True)
    fullName = serializers.CharField(
        source='full_name',
        max_length=120,
        error_messages={
            'blank': 'Ad Soyad alanı boş bırakılamaz.',
            'required': 'Ad Soyad alanı zorunludur.',
        },
    )
    department = serializers.CharField(
        max_length=100,
        error_messages={
            'blank': 'Departman alanı boş bırakılamaz.',
            'required': 'Departman alanı zorunludur.',
        },
    )
    photoUrl = serializers.URLField(
        source='photo_url',
        max_length=500,
        required=False,
        allow_blank=True,
        default='',
        error_messages={
            'invalid': 'Lütfen http:// veya https:// ile başlayan geçerli bir görsel URL adresi giriniz.',
        },
    )
    birthPlace = serializers.CharField(
        source='birth_place',
        max_length=100,
        error_messages={
            'blank': 'Doğum yeri alanı boş bırakılamaz.',
            'required': 'Doğum yeri alanı zorunludur.',
        },
    )
    birthDate = serializers.DateField(
        source='birth_date',
        format='%Y-%m-%d',
        input_formats=['%Y-%m-%d'],
        error_messages={
            'invalid': 'Doğum tarihi YYYY-AA-GG (Örn: 1994-04-12) biçiminde olmalıdır.',
            'required': 'Doğum tarihi alanı zorunludur.',
        },
    )
    email = serializers.EmailField(
        max_length=150,
        error_messages={
            'blank': 'E-posta alanı boş bırakılamaz.',
            'invalid': 'Lütfen geçerli bir e-posta adresi giriniz.',
            'required': 'E-posta alanı zorunludur.',
        },
    )
    phone = serializers.CharField(
        max_length=30,
        error_messages={
            'blank': 'Telefon alanı boş bırakılamaz.',
            'required': 'Telefon alanı zorunludur.',
        },
    )

    class Meta:
        model = Person
        fields = [
            'id',
            'fullName',
            'department',
            'photoUrl',
            'birthPlace',
            'birthDate',
            'email',
            'phone',
        ]

    def validate_fullName(self, value: str) -> str:
        """Ad Soyad alanının en az 3 karakter olmasını kontrol eder."""
        cleaned = ' '.join(value.strip().split())
        if len(cleaned) < 3:
            raise serializers.ValidationError('Ad Soyad en az 3 karakter olmalıdır.')
        return cleaned

    def validate_department(self, value: str) -> str:
        """Departman bilgisindeki fazla boşlukları temizler."""
        cleaned = ' '.join(value.strip().split())
        if len(cleaned) < 2:
            raise serializers.ValidationError('Departman adı en az 2 karakter olmalıdır.')
        return cleaned

    def validate_birthPlace(self, value: str) -> str:
        """Doğum yeri bilgisindeki fazla boşlukları temizler."""
        cleaned = ' '.join(value.strip().split())
        if len(cleaned) < 2:
            raise serializers.ValidationError('Doğum yeri en az 2 karakter olmalıdır.')
        return cleaned

    def validate_birthDate(self, value: date) -> date:
        """Doğum tarihinin gelecekte veya mantıksız bir yılda olmamasını sağlar."""
        today = date.today()
        if value > today:
            raise serializers.ValidationError('Doğum tarihi bugünden ileri bir tarih olamaz.')
        if value.year < 1920:
            raise serializers.ValidationError('Doğum yılı 1920 ve sonrası olmalıdır.')
        return value

    def validate_email(self, value: str) -> str:
        """E-postayı küçük harfe çevirir ve başka bir kişide kayıtlı olup olmadığını denetler."""
        normalized_email = value.strip().lower()
        queryset = Person.objects.filter(email__iexact=normalized_email)

        # Güncelleme (PUT) işleminde kişinin kendi mevcut kaydını hariç tutarız
        if self.instance is not None:
            queryset = queryset.exclude(pk=self.instance.pk)

        if queryset.exists():
            raise serializers.ValidationError('Bu e-posta adresi başka bir kişi kaydında zaten kullanılıyor.')
        return normalized_email

    def validate_phone(self, value: str) -> str:
        """Telefon numarasının geçerli karakterler ve yeterli rakam içerdiğini kontrol eder."""
        cleaned = value.strip()
        if not re.match(r'^[0-9+\s()-]+$', cleaned):
            raise serializers.ValidationError(
                'Telefon numarası yalnızca rakam, +, boşluk, parantez ve tire içerebilir.'
            )

        digits_only = re.sub(r'\D', '', cleaned)
        if len(digits_only) < 10 or len(digits_only) > 15:
            raise serializers.ValidationError(
                'Telefon numarası 10 ile 15 arasında rakam içermelidir.'
            )
        return cleaned
