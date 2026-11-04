"""
Persons REST API Birim ve Entegrasyon Testleri (tests.py)
Tüm CRUD uç noktalarını, JSON alan adlarını, doğrulama kurallarını ve seed komutunu test eder.
"""

from datetime import date, timedelta
from django.core.management import call_command
from rest_framework import status
from rest_framework.test import APITestCase

from .models import Person


class PersonAPITests(APITestCase):
    """/api/persons ve /api/persons/{id} uç noktalarının kapsamlı testleri."""

    def setUp(self):
        self.person_1 = Person.objects.create(
            full_name='Çetin Öztürkmen',
            department='Dijital Dönüşüm Ofisi',
            photo_url='https://randomuser.me/api/portraits/men/32.jpg',
            birth_place='Eskişehir',
            birth_date=date(1991, 3, 18),
            email='cetin.ozturkmen@itsm-kurumsal.local',
            phone='+90 532 418 27 14',
        )
        self.person_2 = Person.objects.create(
            full_name='Zeynep Korkmazer',
            department='Bilgi Güvenliği ve Uyum',
            photo_url='',
            birth_place='İzmir',
            birth_date=date(1995, 8, 24),
            email='zeynep.korkmazer@itsm-kurumsal.local',
            phone='+90 535 609 83 41',
        )

    def test_get_person_list_returns_camelcase_json_array(self):
        """GET /api/persons tüm kayıtları camelCase JSON dizisi olarak döndürmelidir."""
        response = self.client.get('/api/persons')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIsInstance(response.data, list)
        self.assertEqual(len(response.data), 2)

        expected_keys = {
            'id',
            'fullName',
            'department',
            'photoUrl',
            'birthPlace',
            'birthDate',
            'email',
            'phone',
        }
        self.assertEqual(set(response.data[0].keys()), expected_keys)

    def test_get_person_detail_by_id_success_and_not_found(self):
        """GET /api/persons/{id} var olan kaydı 200 ile, olmayanı 404 ile döndürmelidir."""
        ok_response = self.client.get(f'/api/persons/{self.person_1.id}')
        self.assertEqual(ok_response.status_code, status.HTTP_200_OK)
        self.assertEqual(ok_response.data['fullName'], 'Çetin Öztürkmen')
        self.assertEqual(ok_response.data['birthDate'], '1991-03-18')

        missing_response = self.client.get('/api/persons/99999')
        self.assertEqual(missing_response.status_code, status.HTTP_404_NOT_FOUND)

    def test_post_create_person_success(self):
        """POST /api/persons geçerli JSON gövdesiyle yeni kişi oluşturmalı (201 Created)."""
        payload = {
            'fullName': 'Kuzey Çeliktaş',
            'department': 'Ağ Altyapısı ve Telekom',
            'photoUrl': 'https://randomuser.me/api/portraits/men/15.jpg',
            'birthPlace': 'Bolu',
            'birthDate': '1993-07-19',
            'email': 'kuzey.celiktas@itsm-kurumsal.local',
            'phone': '+90 537 222 33 44',
        }
        response = self.client.post('/api/persons', data=payload, format='json')
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(Person.objects.count(), 3)
        self.assertEqual(response.data['fullName'], 'Kuzey Çeliktaş')

    def test_post_validation_errors_return_400(self):
        """POST /api/persons hatalı tarih, e-posta veya telefonda 400 Bad Request döndürmelidir."""
        tomorrow = (date.today() + timedelta(days=1)).isoformat()
        invalid_payload = {
            'fullName': 'A',  # Çok kısa
            'department': '',
            'photoUrl': 'gecersiz-link',
            'birthPlace': 'Ankara',
            'birthDate': tomorrow,  # Gelecek tarih
            'email': 'hatali-eposta',
            'phone': '123',  # Çok kısa telefon
        }
        response = self.client.post('/api/persons', data=invalid_payload, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('fullName', response.data)
        self.assertIn('department', response.data)
        self.assertIn('photoUrl', response.data)
        self.assertIn('birthDate', response.data)
        self.assertIn('email', response.data)
        self.assertIn('phone', response.data)

    def test_put_update_person_success_and_preserves_own_email(self):
        """PUT /api/persons/{id} kaydı güncellemeli ve kişinin kendi e-postasını kabul etmelidir."""
        update_payload = {
            'fullName': 'Çetin Öztürkmen',
            'department': 'Kıdemli Dijital Dönüşüm Ofisi',
            'photoUrl': self.person_1.photo_url,
            'birthPlace': 'Eskişehir',
            'birthDate': '1991-03-18',
            'email': 'cetin.ozturkmen@itsm-kurumsal.local',
            'phone': '+90 532 999 88 77',
        }
        response = self.client.put(
            f'/api/persons/{self.person_1.id}',
            data=update_payload,
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.person_1.refresh_from_db()
        self.assertEqual(self.person_1.department, 'Kıdemli Dijital Dönüşüm Ofisi')
        self.assertEqual(self.person_1.phone, '+90 532 999 88 77')

    def test_delete_person_removes_permanently(self):
        """DELETE /api/persons/{id} kaydı kalıcı olarak silmeli (204) ve tekrar silmede 404 vermeli."""
        delete_response = self.client.delete(f'/api/persons/{self.person_2.id}')
        self.assertEqual(delete_response.status_code, status.HTTP_204_NO_CONTENT)
        self.assertFalse(Person.objects.filter(id=self.person_2.id).exists())

        second_delete = self.client.delete(f'/api/persons/{self.person_2.id}')
        self.assertEqual(second_delete.status_code, status.HTTP_404_NOT_FOUND)

    def test_seed_command_populates_only_when_empty(self):
        """seed_persons komutu mevcut kullanıcı verilerini ezmemelidir."""
        # Mevcut 2 kayıt varken çalıştırıldığında kayıt sayısı değişmemeli
        call_command('seed_persons')
        self.assertEqual(Person.objects.count(), 2)

        # Veritabanı boşken çalıştırıldığında başlangıç kayıtlarını oluşturmalı
        Person.objects.all().delete()
        call_command('seed_persons')
        self.assertGreaterEqual(Person.objects.count(), 10)
