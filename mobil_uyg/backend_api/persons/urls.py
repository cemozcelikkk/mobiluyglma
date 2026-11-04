"""
Persons Uygulaması URL Tanımları (persons/urls.py)
Hem '/api/persons' hem de '/api/persons/' biçimindeki çağrıları destekler.
"""

from django.urls import path
from .views import PersonDetailAPIView, PersonListCreateAPIView

urlpatterns = [
    path('persons', PersonListCreateAPIView.as_view(), name='person-list-create'),
    path('persons/', PersonListCreateAPIView.as_view(), name='person-list-create-slash'),
    path('persons/<int:pk>', PersonDetailAPIView.as_view(), name='person-detail'),
    path('persons/<int:pk>/', PersonDetailAPIView.as_view(), name='person-detail-slash'),
]
