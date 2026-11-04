# ITSM — Kurumsal Kişi Yönetim Sistemi

**Ders:** Mobil Programlama (Vize Projesi — İstemci-Sunucu REST Mimarisi)  
**Mimari:** Flutter Mobil İstemci (`mobile_app/`) + Python Django REST Framework Sunucu (`backend_api/`) + SQLite Kalıcı Veritabanı

---

## 1. Projenin Amacı ve Kısa Mimari Özeti (Hocaya Sunum Girişi)

> **Sözlü Sunum Özeti:**  
> *"Hocam, geliştirdiğim **ITSM Kurumsal Kişi Yönetim Sistemi**, birbirinden tamamen bağımsız iki katmandan oluşan gerçek bir İstemci-Sunucu (Client-Server) uygulamasıdır. Sunucu tarafında **Python** ve **Django REST Framework** kullanarak verileri kalıcı **SQLite** veritabanında saklayan, gelen verileri doğrulayan ve camelCase **JSON** formatında yanıt üreten 5 uç noktalı bir REST API hazırladım. Mobil tarafta ise **Flutter** ve **Dart** kullanarak ek bir karmaşık durum yönetimi kütüphanesi eklemeden, doğrudan `StatefulWidget`, `setState`, `Navigator`, `http` ve `url_launcher` paketleriyle asenkron (`async/await`) CRUD işlemlerinin tamamını gerçekleştirdim. Uygulamada Kişi Merkezi, ID tabanlı Profil Kartı, Kişi Oluşturma, Bilgi Güncelleme, Silme Onayı ve canlı API verilerinden hesaplanan Genel Bakış istatistik ekranı ile Açık/Koyu tema desteği yer almaktadır."*

---

## 2. Depo Klasör Yapısı ve Dosyaların Görevleri

```text
mobil_uyg/
├── .gitignore                          # Geçici derleme, sanal ortam ve yerel DB dosyalarını Git dışı tutar
├── README.md                           # Kurulum, mimari, kavramlar ve kod savunması rehberi
│
├── backend_api/                        # PYTHON & DJANGO REST FRAMEWORK SUNUCU KATMANI
│   ├── manage.py                       # Django yönetim komutlarını (migrate, runserver, test, seed) çalıştırır
│   ├── requirements.txt                # Backend Python paket bağımlılıkları listesi
│   ├── itsm_server/
│   │   ├── settings.py                 # Veritabanı (SQLite), DRF, CORS, ALLOWED_HOSTS ve dil ayarları
│   │   ├── urls.py                     # Tüm API adreslerini /api/ ön eki altında toplar
│   │   └── wsgi.py                     # Web sunucusu uygulama giriş noktası
│   └── persons/
│       ├── models.py                   # SQLite veritabanındaki Person tablosunun sütun tanımları
│       ├── serializers.py              # Python nesnesi <-> camelCase JSON dönüşümü ve veri doğrulama
│       ├── views.py                    # GET, POST, PUT, DELETE isteklerini işleyen APIView sınıfları
│       ├── urls.py                     # /api/persons ve /api/persons/<id> yönlendirmeleri
│       ├── admin.py                    # Django yönetim paneli kaydı
│       ├── tests.py                    # Tüm CRUD ve doğrulama kurallarını denetleyen 7 otomatik test
│       └── management/commands/
│           └── seed_persons.py         # Yalnızca ilk kurulumda özgün örnek kişiler oluşturan komut
│
└── mobile_app/                         # FLUTTER & DART MOBİL İSTEMCİ KATMANI
    ├── pubspec.yaml                    # Flutter bağımlılıkları (http, url_launcher)
    ├── android/app/src/main/AndroidManifest.xml # INTERNET izni, HTTP cleartext ve tel/mailto intent tanımları
    ├── test/widget_test.dart           # Model, doğrulama, servis ve ekran akışı testleri
    └── lib/
        ├── main.dart                   # Uygulama başlangıç noktası (ItsmApp) ve Light/Dark tema durumu
        ├── config/
        │   ├── api_config.dart         # Emülatör (10.0.2.2), Web/Masaüstü (127.0.0.1) ve Fiziksel Cihaz IP ayarı
        │   └── app_theme.dart          # ITSM kurumsal petrol/turkuaz/beyaz Light ve Dark tema tanımları
        ├── models/
        │   └── person.dart             # Person veri modeli, fromJson, toJson ve baş harf (initials) hesabı
        ├── services/
        │   └── person_api_service.dart # GET, POST, PUT, DELETE HTTP istekleri ve Türkçe hata yönetimi
        ├── utils/
        │   └── validators.dart         # Form alanlarının (e-posta, telefon, tarih, URL, metin) doğrulayıcıları
        ├── screens/
        │   ├── home_shell_screen.dart  # Üst bar, sekme geçişi (Kişi Merkezi / Genel Bakış) ve sağ alt + FAB
        │   ├── person_list_screen.dart # A) Kişi Merkezi: Toplam sayı, arama, departman çipleri ve ListView
        │   ├── person_detail_screen.dart # B) Profil Kartı: ID ile GET, tel/e-posta başlatıcı, sabit Düzenle/Sil
        │   ├── person_create_screen.dart # C) Kişi Oluştur: Doğrulamalı form ve POST isteği
        │   ├── person_edit_screen.dart # D) Bilgi Güncelle: Mevcut verili form ve PUT isteği
        │   └── overview_screen.dart    # F) Genel Bakış: API verilerinden departman dağılım istatistikleri
        └── widgets/
            ├── person_avatar.dart      # Ağ fotoğrafını gösteren, yüklenemezse baş harf avatarı çizen bileşen
            ├── person_card.dart        # Listedeki tekil kişi satırı kartı
            └── delete_confirm_dialog.dart # E) Silme işleminden önce onay alan diyalog penceresi
```

---

## 3. Adım Adım Kurulum ve Çalıştırma Kılavuzu

### Aşama 1: Backend API Kurulumu ve Başlatma (`backend_api/`)

Yeni bir terminal açıp `backend_api` klasörüne geçin:

```powershell
cd backend_api
```

1. **Python sanal ortamını oluşturun ve etkinleştirin:**
   - **Windows (PowerShell):**
     ```powershell
     python -m venv .venv
     .\.venv\Scripts\Activate.ps1
     ```
   - **macOS / Linux:**
     ```bash
     python3 -m venv .venv
     source .venv/bin/activate
     ```

2. **Gerekli paketleri yükleyin:**
   ```powershell
   pip install -r requirements.txt
   ```

3. **SQLite veritabanı tablolarını oluşturun (`migrate`):**
   ```powershell
   python manage.py migrate
   ```

4. **Özgün başlangıç verilerini yükleyin (`seed_persons`):**
   ```powershell
   python manage.py seed_persons
   ```
   > **Not:** `seed_persons` komutu veritabanında kayıt varsa kullanıcı değişikliklerini korumak için mevcut verilere dokunmaz. Veritabanını sıfırlayıp ilk haline döndürmek isterseniz `python manage.py seed_persons --reset` komutunu kullanabilirsiniz.

5. **Backend testlerini çalıştırın (İsteğe bağlı doğrulama):**
   ```powershell
   python manage.py test
   ```

6. **API sunucusunu başlatın:**
   ```powershell
   python manage.py runserver 0.0.0.0:8000
   ```
   > `0.0.0.0:8000` parametresi, hem bilgisayar içinden (`127.0.0.1`), hem Android emülatöründen (`10.0.2.2`), hem de aynı Wi-Fi ağındaki fiziksel telefondan gelen isteklere yanıt verilmesini sağlar.

---

### Aşama 2: Mobil Uygulama Kurulumu ve Çalıştırma (`mobile_app/`)

Backend terminali açık kalırken **ikinci bir terminal** açıp `mobile_app` klasörüne geçin:

```powershell
cd mobile_app
flutter pub get
flutter run
```

#### Derlenmiş Test Paketi (APK) Üretme
Çalıştırılabilir Android APK dosyasını üretmek için:

```powershell
cd mobile_app
flutter build apk --release
```
Üretilen APK dosyası şu dizinde yer alır:  
`mobile_app/build/app/outputs/flutter-apk/app-release.apk`

---

## 4. Emülatör ve Fiziksel Telefon İçin API Adresi Ayarı

Mobil uygulamanın sunucu adresi `mobile_app/lib/config/api_config.dart` dosyasında yönetilir:

1. **Android Emülatörü (Otomatik Çalışır):**
   - Android emülatörü kendi işletim sistemine sahip sanal bir cihaz olduğu için `localhost` veya `127.0.0.1` yazıldığında emülatörün **kendisine** bakar.
   - Ana bilgisayardaki Django sunucusuna ulaşmak için Android'in özel köprü adresi olan **`http://10.0.2.2:8000/api`** otomatik olarak seçilir.

2. **Web (Chrome) veya Masaüstü (Otomatik Çalışır):**
   - Otomatik olarak **`http://127.0.0.1:8000/api`** adresini kullanır.

3. **Fiziksel Android / iOS Telefon (Aynı Wi-Fi Ağında):**
   - Telefon ile bilgisayar **aynı Wi-Fi ağına** bağlı olmalıdır.
   - Bilgisayar terminali üzerinden yerel IPv4 adresinizi öğrenin (`ipconfig` komutuyla `Wireless LAN adapter Wi-Fi -> IPv4 Address`, örn. `192.168.1.42`).
   - Django sunucusunu mutlaka `python manage.py runserver 0.0.0.0:8000` ile başlatın.
   - Uygulamayı şu komutla çalıştırın (veya `api_config.dart` içindeki `defaultValue` satırına IP adresinizi yazın):
     ```powershell
     flutter run --dart-define=API_BASE_URL=http://192.168.1.42:8000/api
     ```

---

## 5. REST API Uç Noktaları (Endpoint Tablosu)

| HTTP Metodu | Uç Nokta (Endpoint) | Görev / Açıklama | Başarı Kodu | Hata Kodları |
| :--- | :--- | :--- | :---: | :---: |
| `GET` | `/api/persons` | Tüm kişileri JSON dizisi (`[...]`) olarak döner. | `200 OK` | `500` |
| `GET` | `/api/persons/{id}` | Belirtilen ID'ye sahip tek kişinin tüm detaylarını döner. | `200 OK` | `404 Not Found` |
| `POST` | `/api/persons` | Gönderilen JSON gövdesini doğrulayıp yeni kişi kaydı oluşturur. | `201 Created` | `400 Bad Request` |
| `PUT` | `/api/persons/{id}` | Belirtilen ID'ye sahip kişinin bilgilerini doğrular ve günceller. | `200 OK` | `400` / `404` |
| `DELETE` | `/api/persons/{id}` | Belirtilen ID'ye sahip kişiyi veritabanından kalıcı olarak siler. | `204 No Content` | `404 Not Found` |

### Örnek JSON Veri Şeması (Payload)
```json
{
  "id": 1,
  "fullName": "Çetin Öztürkmen",
  "department": "Dijital Dönüşüm Ofisi",
  "photoUrl": "https://randomuser.me/api/portraits/men/32.jpg",
  "birthPlace": "Eskişehir",
  "birthDate": "1991-03-18",
  "email": "cetin.ozturkmen@itsm-kurumsal.local",
  "phone": "+90 532 418 27 14"
}
```

---

## 6. Önemli Kod Parçalarının Türkçe Açıklaması

- **`persons/models.py` (`Person`):** Veritabanındaki `persons_person` tablosunun şemasını Python sınıfı olarak tanımlar (ORM — Object Relational Mapping). SQL sorgusu yazmadan `Person.objects.all()` veya `Person.objects.get(pk=pk)` ile kayıt okunmasını sağlar.
- **`persons/serializers.py` (`PersonSerializer`):** İki kritik görevi vardır:
  1. Python/veritabanı tarafındaki `full_name`, `birth_date` alanlarını `source='...'` ile mobil uygulamanın beklediği `fullName`, `birthDate` camelCase JSON anahtarlarına çevirir.
  2. `validate_email`, `validate_phone`, `validate_birthDate` metotlarıyla hatalı veya mükerrer veriyi veritabanına ulaşmadan yakalayıp `400 Bad Request` döner.
- **`persons/views.py` (`PersonListCreateAPIView` & `PersonDetailAPIView`):** Gelen HTTP isteğinin metoduna göre (`get`, `post`, `put`, `delete`) ilgili Python fonksiyonunu çalıştırır ve uygun HTTP durum koduyla `Response` üretir.
- **`lib/models/person.dart` (`Person.fromJson` & `toJson`):** Dart tip güvenli (type-safe) bir dildir. API'den gelen `Map<String, dynamic>` sözlüğünü `Person.fromJson` ile Dart nesnesine çevirir; formdan sunucuya veri yollarken `toJson()` ile tekrar `Map` yapısına dönüştürür.
- **`lib/services/person_api_service.dart` (`PersonApiService`):** Tüm `http.get`, `http.post`, `http.put`, `http.delete` çağrılarını tek merkezde toplar. Türkçe karakter bozulmasını önlemek için `utf8.decode(response.bodyBytes)` kullanır ve bağlantı koptuğunda `ApiException` fırlatarak ekranın çökmesini engeller.
- **`lib/widgets/person_avatar.dart` (`PersonAvatar`):** `Image.network` bileşeninin `errorBuilder` parametresini kullanarak görsel bağlantısı boş veya bozuk olduğunda kişinin ad-soyad baş harflerinden (`Çetin Öztürkmen -> ÇÖ`) dairesel kurumsal avatar çizer.

---

## 7. Temel Kavramlar Sözlüğü (Örneklerle)

- **API & REST API:** İki yazılımın (Flutter mobil uygulama ile Django sunucu) belirli kurallar ve URL adresleri üzerinden haberleşme sözleşmesidir.
- **HTTP & Durum Kodları:** İstemci ve sunucu arasındaki iletişim protokolüdür. `200 OK` (başarılı okuma/güncelleme), `201 Created` (yeni kayıt üretildi), `204 No Content` (başarıyla silindi, gövde boş), `400 Bad Request` (form/veri doğrulama hatası), `404 Not Found` (aranan ID yok).
- **JSON (JavaScript Object Notation):** Python'daki `dict` yapısına çok benzeyen, diller arası hafif metin tabanlı veri taşıma biçimidir (`{"fullName": "Zeynep Korkmazer"}`).
- **GET / POST / PUT / DELETE:** Sırasıyla veri **okuma** (`GET`), yeni veri **ekleme** (`POST`), mevcut veriyi **güncelleme** (`PUT`) ve veriyi **silme** (`DELETE`) komutlarıdır (CRUD: Create, Read, Update, Delete).
- **`async` / `await` ve `Future`:** Ağ üzerinden sunucudan yanıt gelmesi milisaniyeler veya saniyeler sürer. `async/await` kullanılmazsa telefon ekranı yanıt gelene kadar donar. `Future<List<Person>>` "gelecekte tamamlanacak kişi listesi sözü" demektir; `await` ise arayüzü dondurmadan yanıtın gelmesini bekler.
- **Model:** Verinin uygulama içindeki nesne karşılığıdır (Backend'de veritabanı tablosunu, Flutter'da Dart nesnesini temsil eder).
- **Serializer:** Backend'deki veritabanı model nesnesini ağ üzerinden gönderilebilecek JSON metnine çeviren (ve tersini yapan) dönüştürücü ve doğrulayıcı katmandır.

---

## 8. Canlı Kod Savunması: Hocanın Sorabileceği 28 Teknik Soru ve Cevapları

1. **Soru:** Uygulama ilk açıldığında kişi listesi ekrana nasıl geliyor?  
   **Cevap:** `HomeShellScreen` içindeki `initState()` yaşam döngüsü metodu ilk açılışta bir kez çalışır ve `_fetchPersons()` fonksiyonunu çağırır. Bu fonksiyon `PersonApiService.getPersons()` ile `GET /api/persons` isteği atar, gelen JSON dizisini `Person.fromJson` ile listeye çevirir ve `setState()` çağırarak ekranı çizer.

2. **Soru:** Neden Android emülatöründe `localhost` yerine `10.0.2.2` kullandın?  
   **Cevap:** Emülatör kendi sanal ağ kartına sahip ayrı bir işletim sistemidir; `127.0.0.1` yazarsam emülatör kendi içinde çalışan bir sunucu arar. Android emülatörü ana bilgisayara (host) ulaşmak için `10.0.2.2` özel yönlendirme IP'sini kullanır.

3. **Soru:** Fiziksel telefonda çalıştırırken neyi değiştirmen gerekir?  
   **Cevap:** Telefon ve bilgisayarı aynı Wi-Fi ağına bağlarım, Django'yu `0.0.0.0:8000` ile çalıştırırım ve `api_config.dart` dosyasına (veya `--dart-define` parametresine) bilgisayarımın yerel IPv4 adresini (`192.168.x.x`) veririm.

4. **Soru:** `StatefulWidget` ile `StatelessWidget` arasındaki fark nedir?  
   **Cevap:** `StatelessWidget` (örn. `PersonCard`, `PersonAvatar`) dışarıdan aldığı veri değişmedikçe kendi içinde durum değiştirmeyen durağan bileşendir. `StatefulWidget` (örn. `PersonDetailScreen`, `PersonCreateScreen`) yüklenme durumu, form girdisi veya API yanıtı gibi zamanla değişen verileri tutar ve `setState()` ile ekranı yeniden çizer.

5. **Soru:** `setState()` tam olarak ne yapar? Çağırmazsak ne olur?  
   **Cevap:** Değişkenin değerini güncelledikten sonra Flutter'a *"bu widget'ın durumu değişti, `build()` metodunu tekrar çalıştırıp ekranı yenile"* bildirimi yapar. Çağırmazsak değişken bellekte değişir ama ekrandaki görüntü eski kalır.

6. **Soru:** Detay sayfasına geçerken zaten listede kişi verisi varken neden tekrar `GET /api/persons/{id}` isteği attın?  
   **Cevap:** Hem proje yönergesinde detay verisinin benzersiz ID üzerinden API'den çekilmesi istendiği için, hem de gerçek kurumsal sistemlerde listedeki özet veri eski kalabileceğinden detay ekranında kaydın veritabanındaki en güncel halini göstermek doğru mimari yaklaşımdır.

7. **Soru:** `Person.fromJson` başındaki `factory` anahtar kelimesi ne işe yarar?  
   **Cevap:** Dart'ta `factory` kurucu metodu, ham bir `Map<String, dynamic>` JSON verisini alıp alanları güvenli biçimde ayrıştırarak geriye hazır bir `Person` nesnesi döndürmemizi sağlar.

8. **Soru:** `person_api_service.dart` içinde neden `response.body` yerine `utf8.decode(response.bodyBytes)` kullandın?  
   **Cevap:** `http` paketi, yanıt başlığında `charset=utf-8` açıkça belirtilmezse varsayılan olarak Latin-1 çözümü yapar ve `ş, ğ, ü, ı, ö, ç` gibi Türkçe karakterler bozuk görünür. `utf8.decode(response.bodyBytes)` ham baytları doğrudan UTF-8 olarak çözdüğü için Türkçe karakterler her zaman düzgün gelir.

9. **Soru:** `POST` ve `PUT` isteklerinde `headers` içine neden `'Content-Type': 'application/json; charset=UTF-8'` ekledin?  
   **Cevap:** Django REST Framework sunucusuna gövdede (`body`) gönderdiğimiz metnin düz yazı değil JSON formatında olduğunu bildirmek için ekledim; aksi halde sunucu veriyi JSON olarak ayrıştıramaz (`415 Unsupported Media Type` hatası verir).

10. **Soru:** `POST` ile `PUT` arasındaki fark nedir?  
    **Cevap:** `POST /api/persons` koleksiyona yeni bir kişi ekler ve sunucu yeni bir `id` üretip `201 Created` döner. `PUT /api/persons/{id}` ise var olan belirli bir ID'deki kaydın bilgilerini günceller ve `200 OK` döner.

11. **Soru:** Silme işleminde sunucu neden `204 No Content` dönüyor?  
    **Cevap:** Kayıt veritabanından silindiği için geriye döndürülecek bir veri gövdesi kalmamıştır; `204` kodu *"işlem başarılı ve yanıt gövdesi boş"* anlamına gelen standart REST durum kodudur.

12. **Soru:** Django'da `APPEND_SLASH = False` ayarını neden yaptın?  
    **Cevap:** Yönergedeki uç noktalar `/api/persons` şeklinde sonunda eğik çizgi (`/`) olmadan tanımlanmıştır. Django'da `APPEND_SLASH = True` kalırsa sonu `/` ile bitmeyen `POST` ve `PUT` istekleri yönlendirme hatası verir. Hem `APPEND_SLASH = False` yaptım hem de `persons/urls.py` içinde `/` olan ve olmayan iki biçimi de tanımladım.

13. **Soru:** `CORS` nedir ve `django-cors-headers` paketini neden kurdun?  
    **Cevap:** Tarayıcılar ve web tabanlı istemciler güvenlik gereği farklı porttan (`localhost:8000` dışından) gelen isteklere varsayılan olarak izin vermez. `django-cors-headers` yanıt başlıklarına izin bilgisi ekleyerek Flutter istemcisinin geliştirme sırasında engellenmeden API ile konuşmasını sağlar.

14. **Soru:** `serializers.py` içindeki `source='full_name'` ifadesi neden var?  
    **Cevap:** Python/PEP 8 standartlarında değişken ve model alanları `snake_case` (`full_name`) yazılırken, proje yönergesindeki JSON şeması `camelCase` (`fullName`) istemektedir. `source='full_name'` bu iki isimlendirmeyi birbirine temizce bağlar.

15. **Soru:** Güncelleme (`PUT`) yaparken kullanıcının kendi e-postasını değiştirmeden kaydettiğinde neden "bu e-posta zaten kayıtlı" hatası almıyoruz?  
    **Cevap:** `PersonSerializer.validate_email` metodunda `if self.instance is not None: queryset = queryset.exclude(pk=self.instance.pk)` kontrolü yaptım. Böylece güncellenen kişinin kendi satırı mükerrerlik kontrolünden hariç tutulur.

16. **Soru:** Flutter formunda doğrulama (`validation`) nasıl çalışıyor?  
    **Cevap:** `Form` bileşenine bir `GlobalKey<FormState>` bağladım. Kaydet butonuna basıldığında `_formKey.currentState!.validate()` çağrılır; bu metot tüm `TextFormField` alanlarının `validator` fonksiyonlarını çalıştırır. Hepsi `null` dönerse form geçerlidir, herhangi biri metin dönerse o metni kutunun altında kırmızı uyarı olarak gösterir ve API isteğini durdurur.

17. **Soru:** Form doğrulaması zaten Flutter'da varken neden Backend'de de doğrulama yaptın?  
    **Cevap:** İstemci tarafı doğrulaması kullanıcı deneyimi içindir; ancak birisi Postman veya cURL ile mobil uygulamayı atlayıp doğrudan `/api/persons` adresine hatalı veri gönderebilir. Veritabanı bütünlüğünü korumak için sunucu doğrulaması zorunludur.

18. **Soru:** `TextEditingController` nesneleri için neden `dispose()` metodunu yazdın?  
    **Cevap:** Her `TextEditingController` metin değişikliklerini dinlemek için bellekte kaynak tutar. Sayfa kapandığında (`dispose`) temizlenmezse bellek sızıntısına (memory leak) yol açar.

19. **Soru:** `await` satırından sonra neden `if (!mounted) return;` kontrolü var?  
    **Cevap:** HTTP isteği beklenirken kullanıcı geri tuşuna basıp ekranı kapatmış olabilir. Ekran ağaçtan kaldırıldıysa (`!mounted`) kapanmış bir ekranda `setState` veya `Navigator` çağırmak hataya yol açacağı için önce ekranın hâlâ açık olduğunu kontrol ederiz.

20. **Soru:** Yeni bir kişi eklendiğinde veya detay sayfasında silindiğinde ana sayfadaki liste nasıl otomatik yenileniyor?  
    **Cevap:** `Navigator.of(context).push<bool>(...)` asenkron bir `Future` döner. Alt ekran işlemi bitirince `Navigator.pop(true)` ile kapanır. Ana ekrandaki `if (created == true) await _fetchPersons();` satırı bu `true` değerini yakalar ve listeyi API'den yeniden çeker.

21. **Soru:** Profil fotoğrafı URL'si kırık olduğunda uygulama neden çökmüyor?  
    **Cevap:** `PersonAvatar` bileşeninde `Image.network` fonksiyonunun `errorBuilder` geri çağrısını kullandım. Görsel indirilemediğinde hata yakalanır ve `_buildInitialsFallback` çalışarak kişinin ad-soyad baş harflerinden dairesel avatar çizer.

22. **Soru:** Telefon ve e-posta tıklaması nasıl çalışıyor?  
    **Cevap:** `url_launcher` paketindeki `launchUrl` fonksiyonuna telefon için `Uri(scheme: 'tel', path: ...)` ve e-posta için `Uri(scheme: 'mailto', path: ...)` verilir. Ayrıca Android 11+ paket görünürlüğü kuralı gereği `AndroidManifest.xml` içindeki `<queries>` bölümüne `tel` ve `mailto` niyetleri (intent) tanımlanmıştır.

23. **Soru:** `AndroidManifest.xml` içindeki `android:usesCleartextTraffic="true"` ne işe yarar?  
    **Cevap:** Android 9 ve üzeri sürümler varsayılan olarak şifresiz `http://` trafiğini engeller (`https://` zorlar). Yerelde çalışan geliştirme sunucumuz `http://` kullandığı için bu ayar olmadan APK sunucuya bağlanamaz.

24. **Soru:** Genel Bakış ekranındaki istatistikler veritabanından ayrı bir tablodan mı geliyor?  
    **Cevap:** Hayır, veri tutarsızlığı olmaması için `/api/persons` ucundan çekilen canlı `List<Person>` verisi üzerinden `_calculateDepartmentDistribution()` fonksiyonu ile anlık olarak `Map<String, int>` sözlüğünde gruplanıp yüzdeleri hesaplanmaktadır.

25. **Soru:** Sunucu kapatılıp tekrar açıldığında veriler neden kaybolmuyor?  
    **Cevap:** Veriler RAM üzerindeki geçici bir listede değil, diske yazılan `backend_api/db.sqlite3` ilişkisel veritabanı dosyasında saklanmaktadır.

26. **Soru:** `seed_persons` komutu ikinci kez çalıştırılırsa kullanıcının eklediği kişiler silinir mi?  
    **Cevap:** Silinmez. `seed_persons.py` içinde `if Person.objects.exists(): return` kontrolü vardır; yalnızca veritabanı tamamen boşken örnek veri ekler.

27. **Soru:** Dart'ta `int? id` yanındaki soru işareti (`?`) ne anlama gelir?  
    **Cevap:** Dart'ın Null Safety özelliğidir. `String fullName` asla `null` olamazken, `int? id` alanı `null` olabilir demektir. Çünkü yeni kişi oluştururken (`POST` öncesi) henüz veritabanı `id` atamamıştır, bu yüzden `id` başlangıçta `null` olur.

28. **Soru:** Açık ve koyu tema geçişi nasıl çalışıyor?  
    **Cevap:** Kök widget olan `ItsmApp` içinde `ThemeMode _themeMode` değişkeni tutulur. Üst bardaki tema butonuna basıldığında `_toggleTheme()` fonksiyonu `setState` ile bu değeri `ThemeMode.light` ve `ThemeMode.dark` arasında değiştirir; `MaterialApp` ise `AppTheme.lightTheme` veya `AppTheme.darkTheme` paletini uygular.

---

## 9. Canlı Kod Savunmasında İstenebilecek Küçük Değişiklik Örnekleri

Mülakat sırasında hocanın isteyebileceği anlık müdahaleler ve nokta atışı yapılacak yerler:

1. **"Liste kartında departman yerine telefon numarasını gösteriniz."**  
   - **Dosya:** `mobile_app/lib/widgets/person_card.dart`  
   - **Değişiklik:** `person.department` yazan `Text` satırını `person.phone` olarak değiştirin (isterseniz solundaki `Icons.apartment_rounded` ikonunu da `Icons.phone_outlined` yapın).

2. **"Silme onayı penceresindeki 'Kişiyi Sil' butonunun rengini kırmızı yerine turuncu/lacivert yapınız."**  
   - **Dosya:** `mobile_app/lib/widgets/delete_confirm_dialog.dart`  
   - **Değişiklik:** `FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed, ...)` satırındaki `AppTheme.dangerRed` değerini `Colors.orange` veya `AppTheme.navyPrimary` yapın.

3. **"Ana sayfadaki arama kutusunun doğum yerine göre de arama yapmasını sağlayınız."**  
   - **Dosya:** `mobile_app/lib/screens/person_list_screen.dart`  
   - **Değişiklik:** `_computeFilteredPersons()` içindeki `return` koşulunun sonuna `|| person.birthPlace.toLowerCase().contains(query)` ekleyin.

4. **"Yeni eklenen kişiler en üstte değil, isme göre alfabetik A'dan Z'ye sıralansın."**  
   - **Dosya:** `backend_api/persons/models.py`  
   - **Değişiklik:** `class Meta:` altındaki `ordering = ['-id']` satırını `ordering = ['full_name']` olarak değiştirin.

5. **"Uygulama ilk açıldığında Açık tema yerine Koyu (Dark) tema ile başlasın."**  
   - **Dosya:** `mobile_app/lib/main.dart`  
   - **Değişiklik:** `ThemeMode _themeMode = ThemeMode.light;` satırını `ThemeMode _themeMode = ThemeMode.dark;` yapın.

6. **"Ad Soyad doğrulamasını en az 3 karakter yerine en az 5 karakter yapınız."**  
   - **Dosya:** Hem `mobile_app/lib/utils/validators.dart` (`if (text.length < 5)`) hem de `backend_api/persons/serializers.py` (`if len(cleaned) < 5:`) satırındaki `3` sayısını `5` yapın.

---

## 10. Açık Kaynak Mimari Referansları ve Lisans Uyumu

Bu projedeki tüm kaynak kodlar ve kurgusal örnek veriler proje gereksinimlerine özel olarak sıfırdan yazılmıştır. Klasör ayrımı, REST servis katmanı ve form doğrulama kalıplarında aşağıdaki açık kaynak projelerin standart yaklaşımlarından yararlanılmıştır:

- **Django REST Framework (`encode/django-rest-framework`)** — *BSD-3-Clause Lisansı* (`APIView` ve `ModelSerializer` mimarisi)
- **django-cors-headers (`adamchainz/django-cors-headers`)** — *MIT Lisansı* (CORS ara katman yapılandırması)
- **Flutter Official Samples & Networking Cookbook (`flutter/samples`, `docs.flutter.dev`)** — *BSD-3-Clause Lisansı* (`http` paketi ile `async/await` CRUD servis deseni ve `FormState` doğrulaması)
- **pygraz/django-flutter-example** — *MIT Lisansı* (Tek depoda bağımsız Django backend ve Flutter istemci klasör organizasyonu)
