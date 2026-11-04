"""
Person Veritabanı Modeli (models.py)
SQLite veritabanındaki 'persons_person' tablosunun yapısını tanımlar.
"""

from django.db import models


class Person(models.Model):
    """Kurumsal kişi kaydını temsil eden veritabanı modeli."""

    full_name = models.CharField(
        max_length=120,
        verbose_name='Ad Soyad',
    )
    department = models.CharField(
        max_length=100,
        verbose_name='Departman',
    )
    photo_url = models.URLField(
        max_length=500,
        blank=True,
        default='',
        verbose_name='Profil Fotoğrafı URL',
    )
    birth_place = models.CharField(
        max_length=100,
        verbose_name='Doğum Yeri',
    )
    birth_date = models.DateField(
        verbose_name='Doğum Tarihi',
    )
    email = models.EmailField(
        max_length=150,
        unique=True,
        verbose_name='E-posta',
    )
    phone = models.CharField(
        max_length=30,
        verbose_name='Telefon',
    )

    class Meta:
        verbose_name = 'Kişi'
        verbose_name_plural = 'Kişiler'
        # Yeni eklenen kişinin listede en üstte görünmesi için ID'ye göre azalan sıralama
        ordering = ['-id']

    def __str__(self) -> str:
        return f'{self.full_name} ({self.department})'
