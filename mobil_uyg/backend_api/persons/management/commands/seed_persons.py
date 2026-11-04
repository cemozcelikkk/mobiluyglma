"""
Başlangıç Verisi Üretme Komutu (seed_persons.py)
Kullanım:
  python manage.py seed_persons          -> Yalnızca veritabanı boşsa örnek kayıtları ekler.
  python manage.py seed_persons --reset  -> Tüm kayıtları silip başlangıç verilerini yeniden yükler.
"""

from datetime import date
from django.core.management.base import BaseCommand
from persons.models import Person


INITIAL_PERSONS = [
    {
        'full_name': 'Çetin Öztürkmen',
        'department': 'Dijital Dönüşüm Ofisi',
        'photo_url': 'https://randomuser.me/api/portraits/men/32.jpg',
        'birth_place': 'Eskişehir',
        'birth_date': date(1991, 3, 18),
        'email': 'cetin.ozturkmen@itsm-kurumsal.local',
        'phone': '+90 532 418 27 14',
    },
    {
        'full_name': 'Zeynep Korkmazer',
        'department': 'Bilgi Güvenliği ve Uyum',
        'photo_url': 'https://randomuser.me/api/portraits/women/44.jpg',
        'birth_place': 'İzmir',
        'birth_date': date(1995, 8, 24),
        'email': 'zeynep.korkmazer@itsm-kurumsal.local',
        'phone': '+90 535 609 83 41',
    },
    {
        'full_name': 'Mert Yalçıner',
        'department': 'Sunucu ve Platform Yönetimi',
        'photo_url': 'https://randomuser.me/api/portraits/men/46.jpg',
        'birth_place': 'Bursa',
        'birth_date': date(1989, 11, 7),
        'email': 'mert.yalciner@itsm-kurumsal.local',
        'phone': '+90 542 317 52 90',
    },
    {
        'full_name': 'Elif Demirtaş',
        'department': 'İş Zekası ve Raporlama',
        'photo_url': 'https://randomuser.me/api/portraits/women/65.jpg',
        'birth_place': 'Çanakkale',
        'birth_date': date(1996, 5, 14),
        'email': 'elif.demirtas@itsm-kurumsal.local',
        'phone': '+90 505 784 19 63',
    },
    {
        'full_name': 'Can Türkmenoğlu',
        'department': 'Mobil ve Web Yazılım',
        'photo_url': 'https://randomuser.me/api/portraits/men/22.jpg',
        'birth_place': 'Samsun',
        'birth_date': date(1993, 1, 29),
        'email': 'can.turkmenoglu@itsm-kurumsal.local',
        'phone': '+90 533 892 45 18',
    },
    {
        'full_name': 'Selin Uzunoğlu',
        'department': 'Müşteri Deneyimi ve Destek',
        'photo_url': 'https://randomuser.me/api/portraits/women/28.jpg',
        'birth_place': 'Antalya',
        'birth_date': date(1998, 9, 3),
        'email': 'selin.uzunoglu@itsm-kurumsal.local',
        'phone': '+90 544 261 70 35',
    },
    {
        'full_name': 'Burak Kaplanlı',
        'department': 'Ağ Altyapısı ve Telekom',
        'photo_url': 'https://randomuser.me/api/portraits/men/58.jpg',
        'birth_place': 'Trabzon',
        'birth_date': date(1990, 6, 21),
        'email': 'burak.kaplanli@itsm-kurumsal.local',
        'phone': '+90 536 514 98 22',
    },
    {
        'full_name': 'Aslı Güneysu',
        'department': 'Yazılım Test ve Doğrulama',
        'photo_url': 'https://randomuser.me/api/portraits/women/52.jpg',
        'birth_place': 'Muğla',
        'birth_date': date(1997, 12, 11),
        'email': 'asli.guneysu@itsm-kurumsal.local',
        'phone': '+90 507 643 12 89',
    },
    {
        'full_name': 'Onur Bozkurtlu',
        'department': 'Sunucu ve Platform Yönetimi',
        'photo_url': 'https://randomuser.me/api/portraits/men/75.jpg',
        'birth_place': 'Kayseri',
        'birth_date': date(1992, 4, 16),
        'email': 'onur.bozkurtlu@itsm-kurumsal.local',
        'phone': '+90 538 729 64 07',
    },
    {
        'full_name': 'Ceren Ateşoğlu',
        'department': 'Dijital Dönüşüm Ofisi',
        'photo_url': 'https://randomuser.me/api/portraits/women/17.jpg',
        'birth_place': 'Sinop',
        'birth_date': date(1994, 10, 27),
        'email': 'ceren.atesoglu@itsm-kurumsal.local',
        'phone': '+90 541 903 56 48',
    },
    {
        'full_name': 'Ozan Çelikkol',
        'department': 'Mobil ve Web Yazılım',
        'photo_url': '',  # Baş harf avatarı davranışını doğrudan gözlemlemek için kasıtlı boş bırakıldı
        'birth_place': 'Edirne',
        'birth_date': date(1996, 2, 8),
        'email': 'ozan.celikkol@itsm-kurumsal.local',
        'phone': '+90 530 475 81 26',
    },
]


class Command(BaseCommand):
    help = 'ITSM Kişi Yönetim Sistemi için ilk kurulum örnek verilerini oluşturur.'

    def add_arguments(self, parser):
        parser.add_argument(
            '--reset',
            action='store_true',
            help='Mevcut tüm kişi kayıtlarını silip başlangıç verilerini sıfırdan oluşturur.',
        )

    def handle(self, *args, **options):
        if options['reset']:
            deleted_count, _ = Person.objects.all().delete()
            self.stdout.write(
                self.style.WARNING(f'Mevcut {deleted_count} kayıt temizlendi (--reset).')
            )
        elif Person.objects.exists():
            count = Person.objects.count()
            self.stdout.write(
                self.style.NOTICE(
                    f'Veritabanında zaten {count} kişi kaydı bulunuyor. '
                    'Kullanıcı değişikliklerini korumak için yeni örnek veri eklenmedi.'
                )
            )
            return

        persons_to_create = [Person(**item) for item in INITIAL_PERSONS]
        Person.objects.bulk_create(persons_to_create)

        self.stdout.write(
            self.style.SUCCESS(
                f'Başarılı: {len(persons_to_create)} özgün kurumsal kişi kaydı oluşturuldu.'
            )
        )
