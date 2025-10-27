# ParentCircle Backend API

Ruby on Rails 7.1 API backend for ParentCircle - Vietnam's first smart parenting community platform powered by AI.

## Tech Stack

- **Framework**: Ruby on Rails 7.1 (API mode)
- **Language**: Ruby 3.3.8
- **Database**: PostgreSQL 14+
- **Authentication**: Devise + JWT
- **Real-time**: ActionCable with Redis
- **Background Jobs**: Sidekiq
- **AI Integration**: OpenAI API (GPT)
- **File Storage**: AWS S3
- **Notifications**: Twilio
- **Serialization**: JSON API Serializer

## Features Implemented

### Core APIs

#### Authentication & User Management
- User registration and login with JWT tokens
- Password reset functionality
- Profile management
- Secure token-based authentication

#### Communities
- Create and manage discussion communities
- Join/leave communities
- Post creation and management
- Community membership tracking
- Forum discussions with threaded replies

#### AI Chat Assistant (ParentChat AI)
- OpenAI-powered chatbot for parenting advice
- Real-time chat via ActionCable
- Context-aware responses
- Encrypted chat history
- Vietnamese and English support

#### Family Scheduler
- Family event management
- Task creation and assignment
- AI-powered scheduling suggestions
- Reminders and notifications
- Shared calendar functionality

#### Marketplace
- Item listings for used baby items
- AI moderation for content quality
- Location-based search
- Image uploads via AWS S3
- Availability tracking

#### Dashboard & Analytics
- User engagement metrics
- Community activity tracking
- Task completion statistics
- Real-time data updates

#### Notifications
- Push notifications for events
- Email notifications
- SMS notifications via Twilio
- Customizable notification preferences

## Project Structure

```
backend/
├── app/
│   ├── channels/              # ActionCable channels
│   ├── controllers/
│   │   └── api/v1/           # API endpoints
│   │       ├── authentication_controller.rb
│   │       ├── chat_controller.rb
│   │       ├── communities_controller.rb
│   │       ├── dashboard_controller.rb
│   │       ├── family_events_controller.rb
│   │       ├── marketplace_items_controller.rb
│   │       ├── notifications_controller.rb
│   │       ├── posts_controller.rb
│   │       ├── profile_controller.rb
│   │       ├── registrations_controller.rb
│   │       ├── tasks_controller.rb
│   │       └── users_controller.rb
│   ├── models/
│   │   ├── user.rb
│   │   ├── community.rb
│   │   ├── post.rb
│   │   ├── chat_message.rb
│   │   ├── family_event.rb
│   │   ├── task.rb
│   │   ├── marketplace_item.rb
│   │   ├── notification.rb
│   │   └── community_membership.rb
│   ├── services/
│   │   ├── openai_service.rb      # AI integration
│   │   ├── notification_service.rb
│   │   └── jwt_service.rb
│   ├── jobs/
│   │   ├── email_job.rb
│   │   ├── engagement_calculation_job.rb
│   │   └── task_reminder_job.rb
│   └── lib/
│       ├── json_web_token.rb
│       ├── message.rb
│       └── exception_handler.rb
├── config/
│   ├── routes.rb              # API routes
│   ├── database.yml
│   └── initializers/
├── db/
│   ├── migrate/              # Database migrations
│   └── seeds.rb              # Sample data
└── Gemfile
```

## Database Schema

### Users
- email, encrypted_password (Devise)
- first_name, last_name
- location, children_count
- parenting_goals
- profile_image_url

### Communities
- name, description
- category, icon
- member_count
- user_id (creator)

### Posts
- title, content
- community_id, user_id
- likes_count, replies_count

### Chat Messages
- user_id, message
- ai_response
- encrypted storage

### Family Events
- title, description
- start_time, end_time
- location, user_id

### Tasks
- title, description
- due_date, priority
- completed, assigned_to
- user_id

### Marketplace Items
- title, description, price
- location, condition
- available
- user_id, images (S3 URLs)

### Notifications
- user_id, notification_type
- title, message
- read status

## Getting Started

### Prerequisites

- Ruby 3.3.8
- PostgreSQL 14+
- Redis (for ActionCable and Sidekiq)
- AWS account (for S3)
- OpenAI API key
- Twilio account (optional, for SMS)

### Installation

1. Install Ruby dependencies:
```bash
bundle install
```

2. Configure environment variables:
```bash
# Create .env file
cp .env.example .env
```

Edit `.env` with your credentials:
```bash
# Database
DATABASE_HOST=localhost
DATABASE_NAME=parentcircle_development
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=your_password

# JWT
JWT_SECRET_KEY=your_jwt_secret_key

# OpenAI
OPENAI_API_KEY=your_openai_api_key

# AWS S3
AWS_ACCESS_KEY_ID=your_aws_access_key
AWS_SECRET_ACCESS_KEY=your_aws_secret_key
AWS_REGION=ap-southeast-1
AWS_BUCKET=parentcircle-uploads

# Twilio (optional)
TWILIO_ACCOUNT_SID=your_twilio_account_sid
TWILIO_AUTH_TOKEN=your_twilio_auth_token
TWILIO_PHONE_NUMBER=your_twilio_phone_number

# Frontend URL (for CORS)
FRONTEND_URL=http://localhost:3002

# Redis
REDIS_URL=redis://localhost:6379/0
```

3. Setup database:
```bash
# Create database
rails db:create

# Run migrations
rails db:migrate

# Seed sample data
rails db:seed
```

4. Start Redis (required for ActionCable and Sidekiq):
```bash
redis-server
```

5. Start Sidekiq (for background jobs):
```bash
bundle exec sidekiq
```

6. Start Rails server:
```bash
rails server -p 3003
```

The API will be available at `http://localhost:3003`

## Available Scripts

- `rails server` - Start development server on port 3003
- `rails console` - Open Rails console
- `rails db:migrate` - Run database migrations
- `rails db:seed` - Seed database with sample data
- `rails db:reset` - Drop, create, migrate, and seed database
- `bundle exec sidekiq` - Start background job processor
- `rails routes` - List all API routes
- `rubocop` - Run code style checker

## API Endpoints

### Authentication

#### Register
```bash
POST /api/v1/users
Content-Type: application/json

{
  "user": {
    "email": "parent@example.com",
    "password": "password123",
    "password_confirmation": "password123",
    "first_name": "Nguyen",
    "last_name": "Van A",
    "location": "Ha Noi"
  }
}

Response: 201 Created
{
  "user": { ... },
  "token": "jwt_token_here"
}
```

#### Login
```bash
POST /api/v1/users/sign_in
Content-Type: application/json

{
  "user": {
    "email": "parent@example.com",
    "password": "password123"
  }
}

Response: 200 OK
{
  "user": { ... },
  "token": "jwt_token_here"
}
```

#### Logout
```bash
DELETE /api/v1/users/sign_out
Authorization: Bearer jwt_token_here

Response: 200 OK
```

### Communities

```bash
# List communities
GET /api/v1/communities
Authorization: Bearer jwt_token_here

# Get community details
GET /api/v1/communities/:id
Authorization: Bearer jwt_token_here

# Create community
POST /api/v1/communities
Authorization: Bearer jwt_token_here
Content-Type: application/json

{
  "community": {
    "name": "Hanoi Parents",
    "description": "Community for parents in Hanoi",
    "category": "local"
  }
}

# Join community
POST /api/v1/communities/:id/join
Authorization: Bearer jwt_token_here

# Get community posts
GET /api/v1/communities/:id/posts
Authorization: Bearer jwt_token_here
```

### Posts

```bash
# Create post
POST /api/v1/posts
Authorization: Bearer jwt_token_here
Content-Type: application/json

{
  "post": {
    "title": "Sleep training tips",
    "content": "Here are some tips...",
    "community_id": 1
  }
}

# Get post
GET /api/v1/posts/:id
Authorization: Bearer jwt_token_here

# Update post
PUT /api/v1/posts/:id
Authorization: Bearer jwt_token_here

# Delete post
DELETE /api/v1/posts/:id
Authorization: Bearer jwt_token_here
```

### AI Chat

```bash
# Send chat message
POST /api/v1/chat/query
Authorization: Bearer jwt_token_here
Content-Type: application/json

{
  "message": "How to handle picky eating?"
}

Response: 200 OK
{
  "response": "Here are some strategies...",
  "sources": [...]
}
```

### Family Scheduler

```bash
# List events
GET /api/v1/family_events
Authorization: Bearer jwt_token_here

# Create event
POST /api/v1/family_events
Authorization: Bearer jwt_token_here
Content-Type: application/json

{
  "family_event": {
    "title": "Doctor Appointment",
    "description": "Annual checkup",
    "start_time": "2025-06-15T10:00:00Z",
    "end_time": "2025-06-15T11:00:00Z",
    "location": "Hanoi Pediatric Clinic"
  }
}

# List tasks
GET /api/v1/tasks
Authorization: Bearer jwt_token_here

# Create task
POST /api/v1/tasks
Authorization: Bearer jwt_token_here
Content-Type: application/json

{
  "task": {
    "title": "Buy diapers",
    "description": "Size 3",
    "due_date": "2025-06-10",
    "priority": "high"
  }
}
```

### Marketplace

```bash
# List items
GET /api/v1/marketplace_items
Authorization: Bearer jwt_token_here

# Search items by location
GET /api/v1/marketplace_items?location=Hanoi
Authorization: Bearer jwt_token_here

# Get item details
GET /api/v1/marketplace_items/:id
Authorization: Bearer jwt_token_here

# Create listing
POST /api/v1/marketplace_items
Authorization: Bearer jwt_token_here
Content-Type: multipart/form-data

{
  "marketplace_item": {
    "title": "Baby Stroller",
    "description": "Gently used, excellent condition",
    "price": 500000,
    "location": "Hanoi",
    "condition": "like_new"
  },
  "images": [file1, file2]
}
```

### Dashboard

```bash
# Get engagement metrics
GET /api/v1/dashboard/engagement
Authorization: Bearer jwt_token_here

Response: 200 OK
{
  "posts_created": 15,
  "replies_made": 42,
  "tasks_completed": 8,
  "queries_asked": 25
}

# Get statistics
GET /api/v1/dashboard/stats
Authorization: Bearer jwt_token_here

Response: 200 OK
{
  "total_communities": 12,
  "active_users": 1250,
  "total_posts": 3400
}
```

## Authentication

The API uses JWT (JSON Web Tokens) for authentication.

### Token Flow
1. User registers or logs in
2. Server returns JWT token
3. Client stores token (localStorage, cookies, etc.)
4. Client includes token in Authorization header for all requests:
   ```
   Authorization: Bearer your_jwt_token_here
   ```
5. Server validates token and returns user data or error

### Token Expiration
- Tokens expire after 24 hours
- Frontend must handle token refresh or require re-login

## Background Jobs

### Sidekiq Jobs

#### EmailJob
- Sends email notifications
- Processes welcome emails, password resets

#### EngagementCalculationJob
- Calculates user engagement scores
- Runs daily to update metrics

#### TaskReminderJob
- Sends task reminders
- Runs hourly to check due tasks

### Running Sidekiq
```bash
bundle exec sidekiq
```

### Monitoring Sidekiq
Access Sidekiq web UI (if enabled):
```
http://localhost:3003/sidekiq
```

## Testing

### Run Tests
```bash
# Run all tests
rails test

# Run specific test file
rails test test/controllers/api/v1/communities_controller_test.rb

# Run with coverage
COVERAGE=true rails test
```

### Test Accounts
The seed file creates test accounts:
```
Email: parent1@example.com
Password: password123

Email: parent2@example.com
Password: password123

Email: parent3@example.com
Password: password123
```

## OpenAI Integration

### Setup
```ruby
# app/services/openai_service.rb
class OpenaiService
  def initialize
    @client = OpenAI::Client.new(
      access_token: ENV['OPENAI_API_KEY']
    )
  end

  def chat(message)
    response = @client.chat(
      parameters: {
        model: "gpt-4",
        messages: [
          { role: "system", content: "You are a helpful parenting assistant." },
          { role: "user", content: message }
        ]
      }
    )
    response.dig("choices", 0, "message", "content")
  end
end
```

### Usage in Controllers
```ruby
# app/controllers/api/v1/chat_controller.rb
def query
  service = OpenaiService.new
  response = service.chat(params[:message])
  render json: { response: response }
end
```

## AWS S3 File Uploads

### Configuration
```ruby
# config/storage.yml
amazon:
  service: S3
  access_key_id: <%= ENV['AWS_ACCESS_KEY_ID'] %>
  secret_access_key: <%= ENV['AWS_SECRET_ACCESS_KEY'] %>
  region: <%= ENV['AWS_REGION'] %>
  bucket: <%= ENV['AWS_BUCKET'] %>
```

### Usage in Models
```ruby
# app/models/marketplace_item.rb
class MarketplaceItem < ApplicationRecord
  has_many_attached :images
end
```

## CORS Configuration

The API is configured to accept requests from the frontend:

```ruby
# config/initializers/cors.rb
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV['FRONTEND_URL'] || 'http://localhost:3002'

    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: true
  end
end
```

## Error Handling

### Standard Error Responses
```json
{
  "error": "Error message",
  "details": "Additional details"
}
```

### HTTP Status Codes
- 200: OK
- 201: Created
- 400: Bad Request
- 401: Unauthorized
- 403: Forbidden
- 404: Not Found
- 422: Unprocessable Entity
- 500: Internal Server Error

## Performance Optimization

### Database Indexing
- Indexed foreign keys
- Indexed frequently queried columns (email, location, category)

### Caching
- Redis for ActionCable
- Fragment caching for expensive queries (planned)

### N+1 Query Prevention
- Use `includes` for associations
- Eager loading where appropriate

## Security Features

### Implemented
- JWT authentication with Devise
- Password encryption with bcrypt
- CORS protection
- SQL injection prevention via ActiveRecord
- XSS protection
- CSRF protection

### Planned
- Rate limiting
- API versioning
- Request throttling
- Content filtering

## Deployment

### Heroku
```bash
# Login to Heroku
heroku login

# Create app
heroku create parentcircle-api

# Set environment variables
heroku config:set JWT_SECRET_KEY=your_secret
heroku config:set OPENAI_API_KEY=your_key
# ... set all other env vars

# Deploy
git push heroku main

# Run migrations
heroku run rails db:migrate

# Seed database
heroku run rails db:seed
```

### Railway
1. Connect GitHub repository
2. Set environment variables in dashboard
3. Deploy automatically on push

### Docker
```bash
# Build image
docker build -t parentcircle-backend .

# Run container
docker run -p 3003:3003 parentcircle-backend
```

## Environment Variables Reference

```bash
# Required
DATABASE_HOST=localhost
DATABASE_NAME=parentcircle_development
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=password
JWT_SECRET_KEY=your_secret_key
OPENAI_API_KEY=your_openai_key

# AWS S3 (Required for file uploads)
AWS_ACCESS_KEY_ID=your_aws_key
AWS_SECRET_ACCESS_KEY=your_aws_secret
AWS_REGION=ap-southeast-1
AWS_BUCKET=your_bucket_name

# Optional
TWILIO_ACCOUNT_SID=your_twilio_sid
TWILIO_AUTH_TOKEN=your_twilio_token
TWILIO_PHONE_NUMBER=your_twilio_number
FRONTEND_URL=http://localhost:3002
REDIS_URL=redis://localhost:6379/0
```

## Documentation

- [API Endpoints Guide](api_endpoints_guide.md)
- [Deployment Instructions](deploy_instructions.md)
- [Testing Authentication](test_auth_endpoints.md)
- [Implemented Features Summary](implemented_features_summary.md)
- [Missing Features Report](missing_features_report.md)

## Troubleshooting

### Database Connection Issues
```bash
# Check PostgreSQL is running
pg_isready

# Reset database
rails db:reset
```

### Redis Connection Issues
```bash
# Check Redis is running
redis-cli ping
# Should return: PONG

# Start Redis
redis-server
```

### JWT Token Issues
- Ensure JWT_SECRET_KEY is set in .env
- Check token expiration (24 hours)
- Verify Authorization header format: `Bearer token`

### OpenAI API Issues
- Verify OPENAI_API_KEY is valid
- Check API quota and billing
- Handle rate limiting in code

## Contributing

1. Create feature branch: `git checkout -b feature/amazing-feature`
2. Run tests: `rails test`
3. Run rubocop: `rubocop`
4. Commit changes: `git commit -m 'Add amazing feature'`
5. Push to branch: `git push origin feature/amazing-feature`
6. Open Pull Request

## License

MIT License - See LICENSE file for details

## Contact

- **Project Repository**: [GitHub](https://github.com/your-username/parent-circle-ai)
- **Issues**: [GitHub Issues](https://github.com/your-username/parent-circle-ai/issues)

---

Built with ❤️ for Vietnamese parents
