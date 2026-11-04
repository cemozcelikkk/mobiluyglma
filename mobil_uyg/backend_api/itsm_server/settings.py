"""
ITSM - Kurumsal Kişi Yönetim Sistemi
Django Ana Ayar Dosyası (settings.py)
"""

from pathlib import Path

# Proje kök dizini (backend_api/)
BASE_DIR = Path(__file__).resolve().parent.parent

# Geliştirme ortamı gizli anahtarı
SECRET_KEY = 'django-insecure-itsm-mobil-programlama-vize-2026-dev-key'

# Geliştirme modunda ayrıntılı hata takibi açık tutulur
DEBUG = True

# Android emülatörü (10.0.2.2), fiziksel telefon (yerel ağ IP'si) ve localhost
# üzerinden gelen tüm HTTP isteklerini kabul etmek için '*' tanımlanır.
ALLOWED_HOSTS = ['*']

# Yüklü uygulamalar ve paketler
INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    # Üçüncü parti paketler
    'corsheaders',
    'rest_framework',
    # Proje modülü
    'persons',
]

# Ara katman yazılımları (Middleware)
# Not: CorsMiddleware mümkün olduğunca en üstte yer almalıdır.
MIDDLEWARE = [
    'corsheaders.middleware.CorsMiddleware',
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
]

ROOT_URLCONF = 'itsm_server.urls'

# Yönergedeki POST /api/persons ve PUT /api/persons/{id} adreslerinin
# sonunda '/' olmadan da yönlendirme hatası vermeden çalışması için kapatılır.
APPEND_SLASH = False

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
            ],
        },
    },
]

WSGI_APPLICATION = 'itsm_server.wsgi.application'

# Kalıcı SQLite veritabanı yapılandırması
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

AUTH_PASSWORD_VALIDATORS = [
    {
        'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator',
    },
    {
        'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator',
    },
    {
        'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator',
    },
    {
        'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator',
    },
]

# Dil ve saat dilimi ayarları
LANGUAGE_CODE = 'tr-tr'
TIME_ZONE = 'Europe/Istanbul'
USE_I18N = True
USE_TZ = True

STATIC_URL = 'static/'
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'

# Geliştirme ortamında Flutter (Mobil/Web/Masaüstü) istemcisinden gelen
# çapraz kaynak (CORS) isteklerine izin verilir.
CORS_ALLOW_ALL_ORIGINS = True

# Django REST Framework varsayılan JSON girdi/çıktı ayarları
REST_FRAMEWORK = {
    'DEFAULT_RENDERER_CLASSES': [
        'rest_framework.renderers.JSONRenderer',
        'rest_framework.renderers.BrowsableAPIRenderer',
    ],
    'DEFAULT_PARSER_CLASSES': [
        'rest_framework.parsers.JSONParser',
    ],
}
