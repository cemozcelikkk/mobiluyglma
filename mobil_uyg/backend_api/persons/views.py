"""
Person API Görünümleri (views.py)
HTTP isteklerini (GET, POST, PUT, DELETE) karşılayan ve JSON yanıtı üreten katman.
Kod savunmasında her HTTP metodunun akışı açıkça görülebilsin diye APIView kullanılmıştır.
"""

from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import Person
from .serializers import PersonSerializer


class PersonListCreateAPIView(APIView):
    """
    /api/persons uç noktasını yönetir:
    - GET  : Tüm kişileri JSON dizisi olarak listeler.
    - POST : Yeni bir kişi kaydı oluşturur.
    """

    def get(self, request: Request) -> Response:
        persons = Person.objects.all()
        serializer = PersonSerializer(persons, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def post(self, request: Request) -> Response:
        serializer = PersonSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class PersonDetailAPIView(APIView):
    """
    /api/persons/{id} uç noktasını yönetir:
    - GET    : Belirtilen ID'ye sahip kişinin detaylarını döner.
    - PUT    : Belirtilen ID'ye sahip kişinin bilgilerini günceller.
    - DELETE : Belirtilen ID'ye sahip kişiyi veritabanından kalıcı olarak siler.
    """

    def _get_person_or_none(self, pk: int) -> Person | None:
        """Yardımcı metot: Kişiyi ID ile arar, bulamazsa None döner."""
        try:
            return Person.objects.get(pk=pk)
        except Person.DoesNotExist:
            return None

    def get(self, request: Request, pk: int) -> Response:
        person = self._get_person_or_none(pk)
        if person is None:
            return Response(
                {'detail': f'ID={pk} olan kişi kaydı bulunamadı.'},
                status=status.HTTP_404_NOT_FOUND,
            )
        serializer = PersonSerializer(person)
        return Response(serializer.data, status=status.HTTP_200_OK)

    def put(self, request: Request, pk: int) -> Response:
        person = self._get_person_or_none(pk)
        if person is None:
            return Response(
                {'detail': f'Güncellenmek istenen kişi (ID={pk}) bulunamadı.'},
                status=status.HTTP_404_NOT_FOUND,
            )

        serializer = PersonSerializer(instance=person, data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_200_OK)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request: Request, pk: int) -> Response:
        person = self._get_person_or_none(pk)
        if person is None:
            return Response(
                {'detail': f'Silinmek istenen kişi (ID={pk}) bulunamadı.'},
                status=status.HTTP_404_NOT_FOUND,
            )

        person.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
