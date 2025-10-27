# URL Shortener API

A high-performance URL shortener service built with Ruby on Rails 8.1, featuring base-62 encoding, Redis caching, and rate limiting.

## Architecture

### Technology Stack
- **Backend**: Ruby on Rails 8.1 (API-only)
- **Database**: PostgreSQL 17
- **Cache**: Redis 7
- **Containerization**: Docker & Docker Compose

### System Components

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Rails API     │    │   PostgreSQL    │    │     Redis       │
│   (Port 3000)   │◄──►│   (Port 5432)   │    │   (Port 6379)   │
│                 │    │                 │    │                 │
│ • Api Layer     │    │ • Storage Layer │    │ • Cache Layer   │
│ • Encode Url    │    │ • Unique Indexes│    │ • 30-day TTL    │
│ • Decode key    │    │                 │    │ • LRU Eviction  │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Data Flow

1. **URL Encoding**:
   - Client sends original URL → Rails validates → PostgreSQL stores → Base-62 encoding → Returns short code

2. **URL Decoding**:
   - Client sends short code → Redis cache check → Database lookup (if cache miss) → Cache update → Return original URL


## How to Run Application

### Prerequisites
- Docker & Docker Compose
- Git

### Quick Start

1. **Clone the repository**:
   ```bash
   git clone https://github.com/amronrails/url-shortner.git 
   cd url-shortner
   ```

2. **Start the application**:
   ```bash
   docker compose up --build -d
   docker compose exec app bin/rails db:create
   docker compose exec app bin/rails db:migrate
   ```

3. **Access the application**:
   - API: http://localhost:3000
   - Health Check: http://localhost:3000/up

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `RAILS_ENV` | Rails environment | `development` |
| `DATABASE_HOST` | PostgreSQL host | `db` |
| `DATABASE_NAME` | Database name | `url_shortner_development` |
| `DATABASE_USERNAME` | Database user | `postgres` |
| `DATABASE_PASSWORD` | Database password | `postgres` |
| `REDIS_URL` | Redis connection URL | `redis://redis:6379/0` |

> These values are already set in docker-compose.yml file.

## Running Tests

### Test Setup

1. **Create test database**:
   ```bash
   docker compose exec app bin/rails db:create RAILS_ENV=test
   docker compose exec app bin/rails db:migrate RAILS_ENV=test
   ```

2. **Run all tests**:
   ```bash
   docker compose exec app bin/rails test
   ```

### Test Configuration

- **Database**: Separate test database (`url_shortner_test`)
- **Cache**: In memory cache instead of redis 

## Endpoints

### Base URL
```
http://localhost:3000/api/v1
```

### 1. Encode URL
**Create a short URL from an original URL**

```http
POST /api/v1/short_urls/encode
Content-Type: application/json

{
  "original_url": "https://www.example.com/very/long/url/path"
}
```

**Response** (201 Created):
```json
{
  "success": true,
  "data": {
    "short_code": "aB3kL9"
  }
}
```

**Error Response** (422 Unprocessable Entity):
```json
{
  "success": false,
  "errors": ["Original url is not a valid URL"]
}
```

### 2. Decode URL
**Retrieve original URL from short code**

```http
GET /api/v1/short_urls/decode
Content-Type: application/json

{
  "short_code": "aB3kL9"
}
```

**Response** (200 OK):
```json
{
  "success": true,
  "data": {
    "original_url": "https://www.example.com/very/long/url/path",
    "cache": "hit"
  }
}
```

**Cache Miss Response**:
```json
{
  "success": true,
  "data": {
    "original_url": "https://www.example.com/very/long/url/path",
    "cache": "miss"
  }
}
```

**Error Response** (404 Not Found):
```json
{
  "success": false,
  "errors": ["Short code not found"]
}
```

### 3. Health Check
**Application health status**

```http
GET /up
```

**Response** (200 OK):
```json
{
  "status": "ok"
}
```

## Security Measures

### 1. Rate Limiting
- **Endpoint**: `/api/v1/short_urls/encode`
- **Limit**: 10 requests per 3 minutes per IP address
- **Implementation**: Custom rate limiting middleware
- **Purpose**: Prevent abuse and spam

### 2. Input Validation
- **URL Format**: Validates HTTP/HTTPS URLs only
- **URL Length**: Maximum 2048 characters
- **Required Fields**: Strong parameters enforcement
- **SQL Injection**: Protected by ActiveRecord ORM

---

## Performance Features

- **Redis Caching**: Sub-millisecond response times for cached URLs
- **Database Indexes**: Optimized for fast lookups
