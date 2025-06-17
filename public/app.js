// API Base URL
const API_BASE_URL = 'http://localhost:3000';

// DOM Elements
const loginForm = document.getElementById('loginForm');
const registerForm = document.getElementById('registerForm');
const todoSection = document.getElementById('todoSection');
const todoInput = document.getElementById('todoInput');
const todoList = document.getElementById('todoList');
const errorMessage = document.getElementById('error-message');
const editModal = document.getElementById('editModal');
const editTodoInput = document.getElementById('editTodoInput');

// State
let currentFilter = 'all';
let todos = [];
let editingTodoId = null;

// Check if user is already logged in
document.addEventListener('DOMContentLoaded', function() {
    const token = localStorage.getItem('token');
    if (token) {
        showTodoSection();
        loadTodos();
    }
});

// Login function
async function login() {
    const email = document.getElementById('loginEmail').value;
    const password = document.getElementById('loginPassword').value;

    if (!email || !password) {
        showError('Please fill in all fields');
        return;
    }

    try {
        const response = await fetch(`${API_BASE_URL}/login`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({ email_address: email, password })
        });

        const data = await response.json();

        if (response.ok) {
            localStorage.setItem('token', data.token);
            showTodoSection();
            loadTodos();
            showError('Login successful!', 'success');
        } else {
            showError(data.error || 'Login failed');
        }
    } catch (error) {
        showError('Network error. Please try again.');
    }
}

// Register function
async function register() {
    const email = document.getElementById('registerEmail').value;
    const password = document.getElementById('registerPassword').value;
    const confirmPassword = document.getElementById('confirmPassword').value;

    if (!email || !password || !confirmPassword) {
        showError('Please fill in all fields');
        return;
    }

    if (password !== confirmPassword) {
        showError('Passwords do not match');
        return;
    }

    try {
        const response = await fetch(`${API_BASE_URL}/register`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                user: {
                    email_address: email,
                    password: password,
                    password_confirmation: confirmPassword
                }
            })
        });

        const data = await response.json();

        if (response.ok) {
            localStorage.setItem('token', data.token);
            showTodoSection();
            loadTodos();
            showError('Registration successful!', 'success');
        } else {
            showError(data.error || data.errors?.join(', ') || 'Registration failed');
        }
    } catch (error) {
        showError('Network error. Please try again.');
    }
}

// Logout function
function logout() {
    localStorage.removeItem('token');
    hideTodoSection();
    showError('Logged out successfully', 'success');
}

// Show todo section
function showTodoSection() {
    document.querySelector('.container').style.display = 'none';
    todoSection.style.display = 'block';
}

// Hide todo section
function hideTodoSection() {
    document.querySelector('.container').style.display = 'block';
    todoSection.style.display = 'none';
}

// Load todos
async function loadTodos() {
    try {
        const response = await fetch(`${API_BASE_URL}/todos`, {
            headers: {
                'Authorization': `Bearer ${localStorage.getItem('token')}`
            }
        });

        if (response.ok) {
            const data = await response.json();
            todos = data.data || [];
            renderTodos();
        } else if (response.status === 401) {
            logout();
        }
    } catch (error) {
        showError('Failed to load todos');
    }
}

// Add todo
async function addTodo() {
    const title = todoInput.value.trim();
    if (!title) {
        showError('Please enter a todo title');
        return;
    }

    try {
        const response = await fetch(`${API_BASE_URL}/todos`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${localStorage.getItem('token')}`
            },
            body: JSON.stringify({ todo: { title } })
        });

        if (response.ok) {
            todoInput.value = '';
            loadTodos();
            showError('Todo added successfully!', 'success');
        } else {
            const data = await response.json();
            showError(data.error || 'Failed to add todo');
        }
    } catch (error) {
        showError('Network error. Please try again.');
    }
}

// Toggle todo completion
async function toggleTodo(id) {
    try {
        const todo = todos.find(t => t.id === id);
        const response = await fetch(`${API_BASE_URL}/todos/${id}`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${localStorage.getItem('token')}`
            },
            body: JSON.stringify({ todo: { completed: !todo.completed } })
        });

        if (response.ok) {
            loadTodos();
        } else {
            const data = await response.json();
            showError(data.error || 'Failed to update todo');
        }
    } catch (error) {
        showError('Network error. Please try again.');
    }
}

// Delete todo
async function deleteTodo(id) {
    if (!confirm('Are you sure you want to delete this todo?')) {
        return;
    }

    try {
        const response = await fetch(`${API_BASE_URL}/todos/${id}`, {
            method: 'DELETE',
            headers: {
                'Authorization': `Bearer ${localStorage.getItem('token')}`
            }
        });

        if (response.ok) {
            loadTodos();
            showError('Todo deleted successfully!', 'success');
        } else {
            const data = await response.json();
            showError(data.error || 'Failed to delete todo');
        }
    } catch (error) {
        showError('Network error. Please try again.');
    }
}

// Edit todo
function editTodo(id) {
    const todo = todos.find(t => t.id === id);
    if (todo) {
        editingTodoId = id;
        editTodoInput.value = todo.title;
        editModal.style.display = 'flex';
        editTodoInput.focus();
    }
}

// Save edit
async function saveEdit() {
    const newTitle = editTodoInput.value.trim();
    if (!newTitle) {
        showError('Please enter a todo title');
        return;
    }

    try {
        const response = await fetch(`${API_BASE_URL}/todos/${editingTodoId}`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${localStorage.getItem('token')}`
            },
            body: JSON.stringify({ todo: { title: newTitle } })
        });

        if (response.ok) {
            cancelEdit();
            loadTodos();
            showError('Todo updated successfully!', 'success');
        } else {
            const data = await response.json();
            showError(data.error || 'Failed to update todo');
        }
    } catch (error) {
        showError('Network error. Please try again.');
    }
}

// Cancel edit
function cancelEdit() {
    editingTodoId = null;
    editTodoInput.value = '';
    editModal.style.display = 'none';
}

// Filter todos
function filterTodos(filter) {
    currentFilter = filter;
    
    // Update active filter button
    document.querySelectorAll('.filter-btn').forEach(btn => {
        btn.classList.remove('active');
    });
    event.target.classList.add('active');
    
    renderTodos();
}

// Render todos
function renderTodos() {
    let filteredTodos = todos;
    
    if (currentFilter === 'pending') {
        filteredTodos = todos.filter(todo => !todo.completed);
    } else if (currentFilter === 'completed') {
        filteredTodos = todos.filter(todo => todo.completed);
    }

    todoList.innerHTML = filteredTodos.map(todo => `
        <div class="todo-item ${todo.completed ? 'completed' : ''}">
            <input type="checkbox" 
                   class="todo-checkbox" 
                   ${todo.completed ? 'checked' : ''} 
                   onchange="toggleTodo(${todo.id})">
            <span class="todo-text">${todo.title}</span>
            <div class="todo-actions">
                <button class="edit-btn" onclick="editTodo(${todo.id})">Edit</button>
                <button class="delete-btn" onclick="deleteTodo(${todo.id})">Delete</button>
            </div>
        </div>
    `).join('');
}

// Show error message
function showError(message, type = 'error') {
    errorMessage.textContent = message;
    errorMessage.className = `error-message ${type}`;
    errorMessage.style.display = 'block';
    
    setTimeout(() => {
        errorMessage.style.display = 'none';
    }, 3000);
}

// Enter key handlers
todoInput.addEventListener('keypress', function(e) {
    if (e.key === 'Enter') {
        addTodo();
    }
});

document.getElementById('loginPassword').addEventListener('keypress', function(e) {
    if (e.key === 'Enter') {
        login();
    }
});

document.getElementById('registerPassword').addEventListener('keypress', function(e) {
    if (e.key === 'Enter') {
        register();
    }
});

document.getElementById('confirmPassword').addEventListener('keypress', function(e) {
    if (e.key === 'Enter') {
        register();
    }
});

// Edit modal event listeners
editTodoInput.addEventListener('keypress', function(e) {
    if (e.key === 'Enter') {
        saveEdit();
    }
});

// Close modal when clicking outside
editModal.addEventListener('click', function(e) {
    if (e.target === editModal) {
        cancelEdit();
    }
});
