# Authentication Endpoints Testing Guide

## Tóm tắt
Đã implement thành công các authentication endpoints cho Rails API với JWT authentication.

## Endpoints đã implement

### 1. Đăng ký (Register/Signup)
**POST** `/api/v1/register` hoặc `/api/v1/signup`

```json
{
  "user": {
    "email": "user@example.com",
    "password": "password123",
    "password_confirmation": "password123",
    "first_name": "Nguyen",
    "last_name": "Van A",
    "location": "Hà Nội",
    "children_ages": [2, 5],
    "parenting_goals": ["sleep_training", "education"],
    "preferences": {
      "language": "vi",
      "notifications": true
    }
  }
}
```

**Response:**
```json
{
  "message": "Account created successfully",
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "exp": "12-31-2024 23:59",
  "user": {
    "id": 1,
    "email": "user@example.com",
    "first_name": "Nguyen",
    "last_name": "Van A",
    "full_name": "Nguyen Van A",
    "location": "Hà Nội",
    "children_ages": [2, 5],
    "parenting_goals": ["sleep_training", "education"],
    "preferences": {
      "language": "vi",
      "notifications": true
    }
  }
}
```

### 2. Đăng nhập (Login)
**POST** `/api/v1/login`

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "exp": "12-31-2024 23:59",
  "user": {
    "id": 1,
    "email": "user@example.com",
    "first_name": "Nguyen",
    "last_name": "Van A",
    "full_name": "Nguyen Van A",
    "location": "Hà Nội",
    "children_ages": [2, 5],
    "parenting_goals": ["sleep_training", "education"],
    "preferences": {
      "language": "vi",
      "notifications": true
    }
  }
}
```

### 3. Đăng xuất (Logout)
**POST** `/api/v1/logout`

Headers: `Authorization: Bearer <token>`

**Response:**
```json
{
  "message": "Logged out successfully"
}
```

### 4. Xem Profile
**GET** `/api/v1/profile`

Headers: `Authorization: Bearer <token>`

**Response:**
```json
{
  "user": {
    "id": 1,
    "email": "user@example.com",
    "first_name": "Nguyen",
    "last_name": "Van A",
    "full_name": "Nguyen Van A",
    "location": "Hà Nội",
    "children_ages": [2, 5],
    "parenting_goals": ["sleep_training", "education"],
    "preferences": {
      "language": "vi",
      "notifications": true
    },
    "created_at": "2024-01-01T00:00:00.000Z",
    "updated_at": "2024-01-01T00:00:00.000Z"
  }
}
```

### 5. Cập nhật Profile
**PUT** `/api/v1/profile`

Headers: `Authorization: Bearer <token>`

```json
{
  "user": {
    "first_name": "Nguyen",
    "last_name": "Van B",
    "location": "TP.HCM",
    "children_ages": [3, 6],
    "parenting_goals": ["education", "health"],
    "preferences": {
      "language": "vi",
      "notifications": false
    }
  }
}
```

### 6. Quên mật khẩu (Forgot Password)
**POST** `/api/v1/forgot-password`

```json
{
  "email": "user@example.com"
}
```

**Response:**
```json
{
  "message": "Password reset instructions sent to your email"
}
```

### 7. Đặt lại mật khẩu (Reset Password)
**POST** `/api/v1/reset-password`

```json
{
  "token": "reset_token_from_email",
  "password": "new_password123",
  "password_confirmation": "new_password123"
}
```

### 8. Thay đổi mật khẩu (Change Password)
**PUT** `/api/v1/change-password`

Headers: `Authorization: Bearer <token>`

```json
{
  "current_password": "old_password123",
  "new_password": "new_password123",
  "password_confirmation": "new_password123"
}
```

### 9. Xóa tài khoản (Delete Account)
**DELETE** `/api/v1/profile`

Headers: `Authorization: Bearer <token>`

```json
{
  "password": "password123"
}
```

## Cách sử dụng JWT Token

Sau khi đăng nhập thành công, bạn sẽ nhận được JWT token. Sử dụng token này trong header cho các request cần authentication:

```
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
```

## Testing với cURL

### Đăng ký
```bash
curl -X POST http://localhost:3000/api/v1/register \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "test@example.com",
      "password": "password123",
      "password_confirmation": "password123",
      "first_name": "Test",
      "last_name": "User",
      "location": "Hà Nội",
      "children_ages": [2, 5],
      "parenting_goals": ["education"],
      "preferences": {"language": "vi"}
    }
  }'
```

### Đăng nhập
```bash
curl -X POST http://localhost:3000/api/v1/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

### Xem profile (cần token)
```bash
curl -X GET http://localhost:3000/api/v1/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

## Error Responses

### 401 Unauthorized
```json
{
  "error": "Invalid credentials"
}
```

### 422 Unprocessable Entity
```json
{
  "message": "Account could not be created",
  "errors": [
    "Email has already been taken",
    "Password is too short (minimum is 6 characters)"
  ]
}
```

### 404 Not Found
```json
{
  "error": "Email not found"
}
```

## Cấu trúc Files đã tạo

```
app/
├── controllers/
│   ├── api/v1/
│   │   ├── authentication_controller.rb
│   │   ├── registrations_controller.rb
│   │   ├── passwords_controller.rb
│   │   └── profile_controller.rb
│   └── concerns/
│       └── authenticable.rb
├── commands/
│   └── authorize_api_request.rb
├── services/
│   └── jwt_service.rb
├── lib/
│   ├── json_web_token.rb
│   ├── exception_handler.rb
│   └── message.rb
└── config/
    └── initializers/
        └── jwt.rb
```

## Environment Variables

Thêm vào file `.env` hoặc environment variables:

```
JWT_SECRET=your_super_secret_jwt_key_here
```

## Bước tiếp theo

1. Setup email configuration cho password reset
2. Implement token blacklisting cho logout
3. Add rate limiting cho authentication endpoints
4. Setup monitoring cho failed authentication attempts
5. Add email verification cho registration