from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login, logout

from tasks.models import Task
from tasks.forms import TaskForm, UserRegisterForm
# Create your views here.

@login_required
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
            login(request, user)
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
        logout(request)
    return redirect('login')