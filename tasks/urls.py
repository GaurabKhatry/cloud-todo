from django.urls import path
from . import views

urlpatterns = [
    path('',views.dashboard, name = 'dashboard'),
    path('create/', views.add_task, name = 'add_task'),
    path('toggle/<int:id>/', views.toggle_task, name = 'toggle_task'),
    path('delete/<int:id>/', views.delete_task, name = 'delete_task'),
    path('login/', views.user_login, name='login'),
    path('register/', views.user_register, name='register'),
    path('logout/', views.user_logout, name='logout'),
]