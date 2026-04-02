#set page(margin: 1in)

= Lab Report: Cloud To-Do Web Application

*Student Name:* [Your Name]  
*Course/Lab:* Web Development Lab 4  
*Submission Date:* 2026-04-02  

== 1. Brief Description of the Project

This project is a comprehensive Django-based cloud to-do web application that demonstrates modern web development concepts including user authentication, database operations, form handling, middleware, routing, and templating.

=== Project Features:

- *User Authentication System:* Registration, login, logout with session management
- *Task Management:* CRUD operations for personal task items  
- *User-Specific Dashboard:* Each user can view, create, update, and delete only their own tasks
- *Task Status Tracking:* Mark tasks as completed or pending
- *Secure Operations:* CSRF protection and authentication decorators on all protected views

=== Technology Stack:

- *Framework:* Django 6.0.3
- *Database:* SQLite3 (Relational Database)
- *Backend:* Python 3.x
- *Frontend:* HTML5 with Django Template Engine
- *Session Management:* Django's built-in session framework
- *Authentication:* Django's authentication system with password hashing


== 2. MVT Architecture of the Project

Django implements the MVT (Model-View-Template) architecture, conceptually equivalent to traditional MVC.

=== Key Components:

- *Model (M):* Data layer in `tasks/models.py` using Django ORM
- *View (V):* Request handlers in `tasks/views.py` with business logic
- *Template (T):* HTML files in `tasks/templates/` for presentation
- *URL Router:* Maps URLs to views in `tasks/urls.py` and `cloud_todo/urls.py`

=== Request-Response Cycle:

1. User accesses URL (e.g., `http://localhost:8000/tasks/`)
2. URL dispatcher matches route to appropriate view
3. View handles authentication, retrieves/modifies data via ORM
4. View renders template with context data
5. HTML response sent to client browser


== 3. Major Components Code Implementation

=== 3.1 Database Model: `tasks/models.py`

Demonstrates: ORM, Relational Database Design, CRUD Framework

```python
from django.db import models
from django.contrib.auth.models import User

class Task(models.Model):
    title = models.CharField(max_length = 256)
    description = models.TextField()
    created_at = models.DateField(auto_now_add=True)
    completed = models.BooleanField(default = False)
    user = models.ForeignKey(User, on_delete=models.CASCADE)
```

*Key Points:*
- ForeignKey creates one-to-many relationship (User has many Tasks)
- auto_now_add sets creation timestamp automatically
- CASCADE delete maintains referential integrity
- Pure ORM approach avoids raw SQL


=== 3.2 Application Routing: `tasks/urls.py`

Demonstrates: URL Routing, HTTP Request Handling

```python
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
```

*Key Points:*
- Angle brackets capture URL parameters
- Named URLs enable reverse lookups in templates
- RESTful routing convention


=== 3.3 Project-Level Routing: `cloud_todo/urls.py`

```python
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    path('tasks/', include('tasks.urls'))
]
```

*Demonstrates:* Modular URL configuration, scalable architecture


=== 3.4 Views and Business Logic: `tasks/views.py`

Demonstrates: Request/Response Handling, Authentication, Authorization, CRUD Operations, Sessions

```python
from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login, logout
from tasks.models import Task
from tasks.forms import TaskForm, UserRegisterForm

@login_required  # Protects with authentication
def dashboard(request):
    tasks = Task.objects.filter(user=request.user)
    return render(request, 'dashboard.html', {'tasks' : tasks})

@login_required
def add_task(request):
    if request.method == "POST":
        form = TaskForm(request.POST)
        if form.is_valid():
            task = form.save(commit=False)
            task.user = request.user
            task.save()
            return redirect('dashboard')
    else:
        form = TaskForm()
    return render(request,'task_form.html', {'form' : form})

@login_required
def delete_task(request, id):
    if request.method == "POST":
        task = get_object_or_404(Task, id = id, user = request.user)
        task.delete()
    return redirect('dashboard')

@login_required
def toggle_task(request, id):
    if request.method == "POST":
        task = get_object_or_404(Task, id=id, user=request.user)
        task.completed = not task.completed
        task.save()
    return redirect('dashboard')

def user_login(request):
    error = None
    if request.method == "POST":
        username = request.POST['username']
        password = request.POST['password']
        user = authenticate(request, username=username, password=password)
        if user is not None:
            login(request, user)  # Creates session
            return redirect('dashboard')
        error = 'Invalid username or password.'
    return render(request, 'login.html', {'error': error})

def user_register(request):
    if request.method == "POST":
        form = UserRegisterForm(request.POST)
        if form.is_valid():
            user = form.save()
            login(request, user)
            return redirect('dashboard')
    else:
        form = UserRegisterForm()
    return render(request, 'register.html', {'form': form})

def user_logout(request):
    if request.method == 'POST':
        logout(request)  # Destroys session
    return redirect('login')
```

*Key Security Points:*
- @login_required enforces authentication
- get_object_or_404() with user filter ensures authorization
- authenticate() verifies credentials before session creation
- password hashing handled automatically by Django


=== 3.5 Forms: `tasks/forms.py`

Demonstrates: Form Data Handling, Validation, Security

```python
from django import forms
from django.contrib.auth.forms import UserCreationForm
from django.contrib.auth.models import User
from tasks.models import Task

class TaskForm(forms.ModelForm):
    class Meta:
        model = Task
        fields = ['title', 'description', 'completed']

class UserRegisterForm(UserCreationForm):
    email = forms.EmailField(required=False)
    class Meta:
        model = User
        fields = ['username', 'email', 'password1', 'password2']
```

*Features:*
- ModelForm auto-generates fields from model
- UserCreationForm includes password hashing and validation
- Form validates before data reaches database
- {% csrf_token %} automatically included in rendered forms


=== 3.6 Configuration: `cloud_todo/settings.py`

```python
INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'tasks'
]

MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
    'cloud_todo.middleware.RequestLoggingMiddleware'
]

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

LOGIN_URL = 'login'
LOGIN_REDIRECT_URL = 'dashboard'
LOGOUT_REDIRECT_URL = 'login'
```

*Demonstrates:* Middleware Stack, Session Management, Database Configuration, Security


=== 3.7 Custom Middleware: `cloud_todo/middleware.py`

```python
import logging

logger = logging.getLogger(__name__)

class RequestLoggingMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response
    
    def __call__(self, request):
        logger.info(f"Request Method: {request.method} Path: {request.path}")
        response = self.get_response(request)
        return response
```

*Demonstrates:* Middleware Pattern, Request Logging, Error Handling


=== 3.8 Templates

*dashboard.html* - Task list with actions:
```html
<h2>My Tasks</h2>
<p><a href="{% url 'add_task' %}">+ Add Task</a></p>
<ul>
    {% for task in tasks %}
    <li>
        {% if task.completed %}
        <span style="text-decoration: line-through;">{{ task.title }}</span>
        {% else %}
        <strong>{{ task.title }}</strong>
        {% endif %}
        <form method="POST" action="{% url 'toggle_task' task.id %}">
            {% csrf_token %}
            <button>Mark {% if task.completed %}Incomplete{% else %}Complete{% endif %}</button>
        </form>
        <form method="POST" action="{% url 'delete_task' task.id %}">
            {% csrf_token %}
            <button>Delete</button>
        </form>
    </li>
    {% empty %}
    <li>No tasks yet.</li>
    {% endfor %}
</ul>
<form action="{% url 'logout' %}" method="post">
    {% csrf_token %}
    <button>Logout</button>
</form>
```

*Demonstrates:* Templating, Form Rendering, CSRF Protection


== 4. Verification Against Requirements

| Requirement | Implementation |
|---|---|
| *Handling Requests & Responses* | All views handle GET/POST; return render() or redirect() |
| *Form Data Handling* | TaskForm, UserRegisterForm with validation |
| *Sessions* | SessionMiddleware; login/logout; LOGIN_REDIRECT_URL |
| *Routing* | URLs in tasks/urls.py and cloud_todo/urls.py |
| *Middleware* | RequestLoggingMiddleware for logging |
| *Templating* | Django template engine with {% %} and {{ }} tags |
| *Database (Relational)* | SQLite3; Task ForeignKey to User |
| *CRUD Operations* | Create (add_task), Read (dashboard), Update (toggle), Delete |
| *ORM Concept* | Task.objects.filter(), task.save(), task.delete() |
| *Authentication* | User registration, login with password hashing |
| *Cookies & Sessions* | Server-side sessions with secure cookies |
| *Security* | CSRF tokens, login_required, get_object_or_404(), password hashing |


== 5. GitHub Repository

*Repository Link:* `https://github.com/[YourUsername]/cloud-todo-app`

Instructions:
1. Create a new repository on GitHub
2. Replace [YourUsername] with your GitHub username
3. Push the project code to this repository
4. Include a README.md with setup instructions


== 6. Application Output Screenshots

Please include screenshots showing:
1. *Registration Page* - User registration form
2. *Login Page* - Login form with validation
3. *Dashboard* - Main task list with completion status
4. *Add Task* - Create new task form
5. *Admin Interface* - Django admin panel


== 7. Key Learning Outcomes Demonstrated

✓ MVT Architecture - Clear Model, View, Template separation
✓ Request/Response Cycle - HTTP handling through middleware and views
✓ Database Design - Relational design with ForeignKey relationships
✓ Authentication System - Registration, login, password hashing
✓ CRUD Operations - All four operations implemented
✓ Form Handling - Server-side validation and processing
✓ Security - CSRF protection, authentication decorators, SQL injection prevention
✓ Middleware - Custom logging middleware pattern
✓ Template Engine - Dynamic content generation


== 8. Conclusion

This Django application successfully demonstrates all learning objectives in a complete, working web application. The Cloud To-Do web application exemplifies professional Django development practices including proper separation of concerns, security-first design, and clean code organization. The modular structure enables easy expansion with features like task categories, due dates, and team collaboration.
