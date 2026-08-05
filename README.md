# PHP Backend Demo (Laravel)

![PHP](https://img.shields.io/badge/PHP-8.2-777BB4?logo=php)
![Laravel](https://img.shields.io/badge/Laravel-10-FF2D20?logo=laravel)
![License](https://img.shields.io/badge/License-MIT-blue)
[![Tests](https://github.com/kamilszwaradzki/php-backend-demo/actions/workflows/tests.yml/badge.svg)](https://github.com/kamilszwaradzki/php-backend-demo/actions/workflows/tests.yml)

A RESTful API for task management built with Laravel 10. Features user authentication, CRUD operations, validation, and comprehensive tests.

## Features

- User authentication with Laravel Sanctum
- Complete task CRUD operations
- Request validation and error handling
- Unit tests with PHPUnit
- Database migrations and seeders
- CORS support for frontend integration
- Docker ready

## Prerequisites

- PHP 8.1 or 8.2
- Composer
- MySQL 5.7+ or SQLite
- (Optional) Docker

## Installation

### Local Development

1. **Clone the repository**
```bash
git clone https://github.com/kamilszwaradzki/php-backend-demo.git
cd php-backend-demo
```

2. **Install dependencies**
```bash
composer install
```

3. **Configure environment**
```bash
cp .env.example .env
php artisan key:generate
```

4. **Configure database**

Edit `.env` file:

**Option A: SQLite (Recommended for demo)**
```env
DB_CONNECTION=sqlite
DB_DATABASE=/absolute/path/to/database/database.sqlite
```

Create the database file:
```bash
touch database/database.sqlite
```

**Option B: MySQL**
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=laravel_tasks
DB_USERNAME=root
DB_PASSWORD=your_password
```

5. **Run migrations**
```bash
php artisan migrate
```

6. **Start development server**
```bash
php artisan serve
```

API will be available at `http://localhost:8000`

### Docker

1. **Build the image**
```bash
docker build -t laravel-task-api .
```

2. **Run the container**
```bash
docker run -p 8000:80 \
  -e DB_CONNECTION=sqlite \
  -e DB_DATABASE=/var/www/html/database/database.sqlite \
  laravel-task-api
```

## Project Structure

```
php-backend-demo/
├── app/
│   ├── Http/
│   │   └── Controllers/
│   │       └── Api/
│   │           ├── AuthController.php    # Authentication endpoints
│   │           └── TaskController.php    # Task CRUD operations
│   └── Models/
│       ├── User.php                      # User model with tasks relation
│       └── Task.php                      # Task model
├── database/
│   └── migrations/
│       ├── *_create_users_table.php
│       └── *_create_tasks_table.php
├── routes/
│   └── api.php                           # API route definitions
├── tests/
│   └── Unit/
│       └── TaskTest.php                  # Unit tests
└── config/
    └── cors.php                          # CORS configuration
```

## API Documentation

Base URL: `http://localhost:8000/api`

### Authentication Endpoints

#### Register User
```http
POST /api/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com"
    },
    "token": "1|abc123..."
  }
}
```

#### Login
```http
POST /api/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "password123"
}
```

#### Logout
```http
POST /api/logout
Authorization: Bearer {token}
```

#### Get Current User
```http
GET /api/me
Authorization: Bearer {token}
```

### Task Endpoints

All task endpoints require authentication via Bearer token.

#### Get All Tasks
```http
GET /api/tasks
Authorization: Bearer {token}
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Complete project",
      "description": "Finish the task management API",
      "status": "in_progress",
      "created_at": "2024-01-04T10:00:00.000000Z",
      "updated_at": "2024-01-04T10:00:00.000000Z"
    }
  ]
}
```

#### Create Task
```http
POST /api/tasks
Authorization: Bearer {token}
Content-Type: application/json

{
  "title": "New task",
  "description": "Task description",
  "status": "pending"
}
```

Status options: `pending`, `in_progress`, `completed`

#### Get Single Task
```http
GET /api/tasks/{id}
Authorization: Bearer {token}
```

#### Update Task
```http
PUT /api/tasks/{id}
Authorization: Bearer {token}
Content-Type: application/json

{
  "title": "Updated title",
  "description": "Updated description",
  "status": "completed"
}
```

#### Delete Task
```http
DELETE /api/tasks/{id}
Authorization: Bearer {token}
```

## Testing

Run all tests:
```bash
php artisan test
```

Run specific test:
```bash
php artisan test --filter TaskTest
```

Run with coverage:
```bash
php artisan test --coverage
```

### Example Test
```php
public function test_can_create_task(): void
{
    $user = User::factory()->create();
    
    $task = Task::create([
        'user_id' => $user->id,
        'title' => 'Test Task',
        'status' => 'pending',
    ]);
    
    $this->assertInstanceOf(Task::class, $task);
}
```

## Database Schema

### Users Table
- `id` - Primary key
- `name` - User's full name
- `email` - Unique email address
- `password` - Hashed password
- `timestamps`

### Tasks Table
- `id` - Primary key
- `user_id` - Foreign key to users
- `title` - Task title (required)
- `description` - Task description (nullable)
- `status` - Enum: pending, in_progress, completed
- `timestamps`

## Configuration

### CORS Settings

Edit `config/cors.php`:
```php
'paths' => ['api/*', 'sanctum/csrf-cookie'],
'allowed_methods' => ['*'],
'allowed_origins' => ['*'], // In production, specify frontend URL
```

### Sanctum Configuration

Edit `.env` to allow frontend domain:
```env
SANCTUM_STATEFUL_DOMAINS=localhost:3000,127.0.0.1:3000
```

## Troubleshooting

### Migration Errors

**Error: Database does not exist**
```bash
# For MySQL
mysql -u root -p -e "CREATE DATABASE laravel_tasks;"

# For SQLite
touch database/database.sqlite
```

### Permission Errors
```bash
chmod -R 775 storage bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache
```

### 500 Internal Server Error

Check logs:
```bash
tail -f storage/logs/laravel.log
```

Clear cache:
```bash
php artisan config:clear
php artisan cache:clear
php artisan route:clear
```

### Token Mismatch Errors

Regenerate application key:
```bash
php artisan key:generate
```

## Performance Optimization

### Production Deployment

```bash
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### Queue Configuration

For background jobs, configure queue in `.env`:
```env
QUEUE_CONNECTION=database
```

Then run:
```bash
php artisan queue:work
```

## Related Projects

- [React Frontend Demo](../react-frontend-demo) - React dashboard UI
- [Go Backend Demo](../go-backend-demo) - Go alternative backend

## Security

- All passwords are hashed using bcrypt
- API routes protected with Sanctum middleware
- CSRF protection enabled
- SQL injection prevention via Eloquent ORM
- Input validation on all endpoints

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Write tests for new features
4. Ensure all tests pass (`php artisan test`)
5. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
6. Push to the branch (`git push origin feature/AmazingFeature`)
7. Open a Pull Request

## License

This project is licensed under the MIT License.

## Author

Kamil Szwaradzki