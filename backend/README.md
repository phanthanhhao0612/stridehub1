# E-commerce Microservices Backend

## Kiến trúc Microservices

### Services
- **Auth Service**: Xác thực JWT, RBAC, quản lý người dùng
- **Product Service**: Quản lý sản phẩm, danh mục, tìm kiếm
- **Order Service**: Xử lý đơn hàng, thanh toán
- **Inventory Service**: Quản lý tồn kho, cập nhật real-time
- **Notification Service**: Push notifications, email, SMS
- **Payment Service**: Tích hợp cổng thanh toán
- **Analytics Service**: Thống kê, báo cáo

### Database Design (8+ Tables)
```sql
-- Users & Authentication
Users (Id, Email, PasswordHash, Role, CreatedAt, UpdatedAt)
UserProfiles (Id, UserId, FullName, Phone, Address, Avatar)
UserSessions (Id, UserId, Token, ExpiresAt, IsActive)

-- Products & Categories
Categories (Id, Name, Description, ParentId, IsActive)
Products (Id, Name, Description, Price, CategoryId, Stock, Images, IsActive)
ProductVariants (Id, ProductId, Size, Color, Price, Stock)

-- Orders & Payments
Orders (Id, UserId, TotalAmount, Status, PaymentMethod, CreatedAt)
OrderItems (Id, OrderId, ProductId, Quantity, Price, VariantId)
Payments (Id, OrderId, Amount, Method, Status, TransactionId)

-- Inventory
Inventory (Id, ProductId, Quantity, Reserved, Available, LastUpdated)
InventoryLogs (Id, ProductId, Type, Quantity, Reason, Timestamp)
```

### Performance Optimization
- Query optimization < 200ms
- Redis caching cho hot data
- Database indexing
- Connection pooling
- Async/await patterns

### Security
- JWT Authentication
- Role-Based Access Control (RBAC)
- API Rate Limiting
- Input validation
- SQL injection prevention

## API Endpoints

### Auth Service
```
POST /api/auth/login
POST /api/auth/register
POST /api/auth/refresh
GET /api/auth/profile
PUT /api/auth/profile
```

### Product Service
```
GET /api/products
GET /api/products/{id}
GET /api/products/search
GET /api/categories
POST /api/products (Admin)
PUT /api/products/{id} (Admin)
DELETE /api/products/{id} (Admin)
```

### Order Service
```
GET /api/orders
GET /api/orders/{id}
POST /api/orders
PUT /api/orders/{id}/status
GET /api/orders/user/{userId}
```

### Inventory Service
```
GET /api/inventory/{productId}
PUT /api/inventory/{productId}
GET /api/inventory/updates
```

## Monitoring & Observability
- Prometheus metrics
- Grafana dashboards
- Health checks
- Logging (Serilog)
- Distributed tracing
- Error tracking

## Deployment
- Docker containers
- Kubernetes orchestration
- CI/CD with Jenkins
- SonarQube code quality
- Blue-green deployment


