from django.urls import path
from . import views

app_name = 'landing'

urlpatterns = [
    path('', views.zen_landing_page, name='zen_landing'),
    path('simple/', views.simple_landing_page, name='simple_landing'),
    path('old/', views.landing_page_view, name='landing_page'),
] 