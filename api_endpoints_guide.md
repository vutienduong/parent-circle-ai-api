# API Endpoints Guide - Family Events, Tasks, và Posts

## 🎉 Tổng quan
Đã implement thành công tất cả endpoints cho 3 controller chính:
- **Family Events** - Quản lý sự kiện gia đình
- **Tasks** - Quản lý công việc/nhiệm vụ
- **Posts** - Quản lý bài viết cộng đồng

## 🔐 Authentication Required
Tất cả endpoints cần JWT token trong header:
```
Authorization: Bearer <your_jwt_token>
```

---

## 📅 FAMILY EVENTS ENDPOINTS

### 1. Lấy danh sách sự kiện
**GET** `/api/v1/family_events`

**Query Parameters:**
- `upcoming=true` - Chỉ lấy sự kiện sắp tới
- `today=true` - Chỉ lấy sự kiện hôm nay
- `start_date=2024-01-01` - Lọc từ ngày
- `end_date=2024-12-31` - Lọc đến ngày
- `search=birthday` - Tìm kiếm theo tên sự kiện

**Response:**
```json
{
  "data": [
    {
      "id": 1,
      "title": "Sinh nhật con",
      "description": "Tổ chức sinh nhật 5 tuổi",
      "start_time": "2024-01-15T10:00:00.000Z",
      "end_time": "2024-01-15T12:00:00.000Z",
      "duration": "2h 0m",
      "is_upcoming": true,
      "is_today": false,
      "created_at": "2024-01-01T00:00:00.000Z",
      "updated_at": "2024-01-01T00:00:00.000Z"
    }
  ],
  "message": "Family events retrieved successfully"
}
```

### 2. Xem chi tiết sự kiện
**GET** `/api/v1/family_events/:id`

### 3. Tạo sự kiện mới
**POST** `/api/v1/family_events`

**Request Body:**
```json
{
  "family_event": {
    "title": "Đi chơi công viên",
    "description": "Đưa con đi chơi công viên Thủ Lệ",
    "start_time": "2024-01-20T09:00:00.000Z",
    "end_time": "2024-01-20T11:00:00.000Z"
  }
}
```

### 4. Cập nhật sự kiện
**PUT** `/api/v1/family_events/:id`

### 5. Xóa sự kiện
**DELETE** `/api/v1/family_events/:id`

---

## ✅ TASKS ENDPOINTS

### 1. Lấy danh sách công việc
**GET** `/api/v1/tasks`

**Query Parameters:**
- `status=pending` - Lọc theo trạng thái (pending/completed)
- `priority=high` - Lọc mức độ ưu tiên cao
- `priority_level=5` - Lọc theo mức độ cụ thể (1-5)
- `due_soon=true` - Công việc sắp hết hạn
- `search=shopping` - Tìm kiếm theo tên/mô tả
- `due_date=2024-01-15` - Lọc theo ngày hết hạn
- `sort=priority` - Sắp xếp (priority/due_date/created_at)

**Response:**
```json
{
  "data": [
    {
      "id": 1,
      "title": "Mua sữa cho con",
      "description": "Mua sữa Vinamilk 2 hộp",
      "completed": false,
      "priority": 4,
      "priority_label": "High",
      "due_date": "2024-01-16",
      "is_overdue": false,
      "is_due_soon": true,
      "days_until_due": 1,
      "created_at": "2024-01-01T00:00:00.000Z",
      "updated_at": "2024-01-01T00:00:00.000Z"
    }
  ],
  "message": "Tasks retrieved successfully"
}
```

### 2. Xem chi tiết công việc
**GET** `/api/v1/tasks/:id`

### 3. Tạo công việc mới
**POST** `/api/v1/tasks`

**Request Body:**
```json
{
  "task": {
    "title": "Đặt lịch khám bác sĩ",
    "description": "Đặt lịch khám định kỳ cho con",
    "priority": 5,
    "due_date": "2024-01-20",
    "completed": false
  }
}
```

### 4. Cập nhật công việc
**PUT** `/api/v1/tasks/:id`

### 5. Xóa công việc
**DELETE** `/api/v1/tasks/:id`

### 6. Chuyển đổi trạng thái hoàn thành
**PATCH** `/api/v1/tasks/:id/toggle_completed`

**Response:**
```json
{
  "data": {
    "id": 1,
    "title": "Mua sữa cho con",
    "completed": true,
    // ... other fields
  },
  "message": "Task marked as completed"
}
```

### 7. Cập nhật nhiều công việc cùng lúc
**PATCH** `/api/v1/tasks/bulk_update`

**Request Body:**
```json
{
  "task_ids": [1, 2, 3],
  "action": "complete"
}
```

**Actions available:**
- `complete` - Đánh dấu hoàn thành
- `incomplete` - Đánh dấu chưa hoàn thành  
- `delete` - Xóa các task

---

## 📝 POSTS ENDPOINTS

### 1. Lấy danh sách bài viết
**GET** `/api/v1/posts`

**Query Parameters:**
- `community_id=1` - Lọc theo cộng đồng
- `my_posts=true` - Chỉ lấy bài viết của tôi
- `my_communities=true` - Bài viết từ cộng đồng tôi tham gia
- `search=parenting` - Tìm kiếm theo tiêu đề/nội dung
- `sort=oldest` - Sắp xếp (oldest/title/newest)
- `page=1` - Trang hiện tại
- `per_page=20` - Số bài viết mỗi trang

**Response:**
```json
{
  "data": {
    "posts": [
      {
        "id": 1,
        "title": "Kinh nghiệm dạy con học toán",
        "content": "Chia sẻ một số phương pháp dạy con học toán hiệu quả...",
        "author": {
          "id": 1,
          "name": "Nguyễn Văn A",
          "location": "Hà Nội"
        },
        "community": {
          "id": 1,
          "name": "Phụ huynh Hà Nội",
          "category": "education"
        },
        "created_at": "2024-01-01T00:00:00.000Z",
        "updated_at": "2024-01-01T00:00:00.000Z",
        "time_ago": "5 giờ trước",
        "is_author": true
      }
    ],
    "pagination": {
      "current_page": 1,
      "per_page": 20,
      "total_count": 50
    }
  },
  "message": "Posts retrieved successfully"
}
```

### 2. Xem chi tiết bài viết
**GET** `/api/v1/posts/:id`

### 3. Tạo bài viết mới
**POST** `/api/v1/posts`

**Request Body:**
```json
{
  "post": {
    "title": "Làm thế nào để con ngủ ngon?",
    "content": "Con tôi 2 tuổi, hay khó ngủ vào ban đêm. Các bạn có kinh nghiệm gì không?",
    "community_id": 1
  }
}
```

### 4. Cập nhật bài viết
**PUT** `/api/v1/posts/:id`

*Chỉ tác giả mới có thể cập nhật*

### 5. Xóa bài viết
**DELETE** `/api/v1/posts/:id`

*Chỉ tác giả mới có thể xóa*

### 6. Lấy bài viết của tôi
**GET** `/api/v1/posts/my_posts`

**Query Parameters:**
- `search=keyword` - Tìm kiếm trong bài viết của tôi
- `page=1` - Trang hiện tại
- `per_page=20` - Số bài viết mỗi trang

### 7. Lấy bài viết theo cộng đồng
**GET** `/api/v1/posts/:id/by_community`

---

## 🧪 TESTING EXAMPLES

### Test Family Events với cURL

```bash
# Tạo sự kiện mới
curl -X POST http://localhost:3000/api/v1/family_events \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "family_event": {
      "title": "Sinh nhật con",
      "description": "Tổ chức sinh nhật 5 tuổi",
      "start_time": "2024-01-20T10:00:00.000Z",
      "end_time": "2024-01-20T12:00:00.000Z"
    }
  }'

# Lấy sự kiện sắp tới
curl -X GET "http://localhost:3000/api/v1/family_events?upcoming=true" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Test Tasks với cURL

```bash
# Tạo task mới
curl -X POST http://localhost:3000/api/v1/tasks \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "task": {
      "title": "Mua sữa cho con",
      "description": "Mua sữa Vinamilk 2 hộp",
      "priority": 4,
      "due_date": "2024-01-20"
    }
  }'

# Đánh dấu task hoàn thành
curl -X PATCH http://localhost:3000/api/v1/tasks/1/toggle_completed \
  -H "Authorization: Bearer YOUR_TOKEN"

# Lấy task sắp hết hạn
curl -X GET "http://localhost:3000/api/v1/tasks?due_soon=true" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Test Posts với cURL

```bash
# Tạo bài viết mới
curl -X POST http://localhost:3000/api/v1/posts \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "post": {
      "title": "Kinh nghiệm dạy con học toán",
      "content": "Chia sẻ một số phương pháp dạy con học toán hiệu quả...",
      "community_id": 1
    }
  }'

# Lấy bài viết của tôi
curl -X GET http://localhost:3000/api/v1/posts/my_posts \
  -H "Authorization: Bearer YOUR_TOKEN"
```

---

## 🎯 SUMMARY

### ✅ **Đã implement hoàn toàn:**

#### **Family Events (5 endpoints):**
- `GET /family_events` - Danh sách sự kiện + filters
- `GET /family_events/:id` - Chi tiết sự kiện
- `POST /family_events` - Tạo sự kiện mới
- `PUT /family_events/:id` - Cập nhật sự kiện
- `DELETE /family_events/:id` - Xóa sự kiện

#### **Tasks (7 endpoints):**
- `GET /tasks` - Danh sách công việc + filters
- `GET /tasks/:id` - Chi tiết công việc
- `POST /tasks` - Tạo công việc mới
- `PUT /tasks/:id` - Cập nhật công việc
- `DELETE /tasks/:id` - Xóa công việc
- `PATCH /tasks/:id/toggle_completed` - Chuyển đổi trạng thái
- `PATCH /tasks/bulk_update` - Cập nhật nhiều task

#### **Posts (7 endpoints):**
- `GET /posts` - Danh sách bài viết + filters + pagination
- `GET /posts/:id` - Chi tiết bài viết
- `POST /posts` - Tạo bài viết mới
- `PUT /posts/:id` - Cập nhật bài viết
- `DELETE /posts/:id` - Xóa bài viết
- `GET /posts/my_posts` - Bài viết của tôi
- `GET /posts/:id/by_community` - Bài viết theo cộng đồng

### 🔥 **Tính năng nổi bật:**
- **Filtering & Search** - Tìm kiếm và lọc mạnh mẽ
- **Sorting** - Sắp xếp linh hoạt
- **Pagination** - Phân trang cho Posts
- **Bulk Operations** - Cập nhật nhiều task cùng lúc
- **Authorization** - Bảo vệ quyền sở hữu
- **Rich Data** - Thông tin chi tiết và calculated fields
- **Vietnamese Support** - Hỗ trợ tiếng Việt

### 🚀 **Sẵn sàng sử dụng:**
Tất cả endpoints đã được implement đầy đủ và sẵn sàng để frontend tích hợp!