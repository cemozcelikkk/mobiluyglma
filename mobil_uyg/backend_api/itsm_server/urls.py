"""
ITSM Ana URL Yönlendirme Dosyası
Tüm API uç noktalarını /api/ ön eki altında toplar.
"""

from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include('persons.urls')),
]
