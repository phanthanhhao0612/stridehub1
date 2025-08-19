# Firestore Database Indexes

This document outlines the required Firestore indexes for the StrideHub application.

## Collection: users
**Purpose**: User account information and profiles

### Single Field Indexes
- `email` (ASC) - for user lookup by email
- `role` (ASC) - for filtering users by role  
- `isActive` (ASC) - for filtering active users
- `createdAt` (DESC) - for sorting by creation date
- `updatedAt` (DESC) - for sorting by last update

### Composite Indexes
- `role` (ASC), `isActive` (ASC), `createdAt` (DESC) - for admin user management
- `isActive` (ASC), `createdAt` (DESC) - for general user queries

## Collection: products
**Purpose**: Product catalog and inventory

### Single Field Indexes
- `name` (ASC) - for product search by name
- `categoryId` (ASC) - for filtering by category
- `brand` (ASC) - for filtering by brand
- `price` (ASC) - for price range filtering
- `isActive` (ASC) - for filtering active products
- `stockQuantity` (ASC) - for inventory management
- `createdAt` (DESC) - for sorting by creation date

### Composite Indexes
- `isActive` (ASC), `createdAt` (DESC) - for listing active products
- `categoryId` (ASC), `isActive` (ASC), `createdAt` (DESC) - for category filtering
- `brand` (ASC), `isActive` (ASC), `createdAt` (DESC) - for brand filtering
- `isActive` (ASC), `price` (ASC) - for price-based queries
- `isActive` (ASC), `stockQuantity` (ASC) - for inventory queries

## Collection: categories
**Purpose**: Product categories

### Single Field Indexes
- `name` (ASC) - for category search
- `isActive` (ASC) - for filtering active categories
- `createdAt` (DESC) - for sorting by creation date

### Composite Indexes
- `isActive` (ASC), `name` (ASC) - for active category listing
- `isActive` (ASC), `createdAt` (DESC) - for admin category management

## Collection: orders
**Purpose**: Customer orders and order management

### Single Field Indexes
- `userId` (ASC) - for user's order history
- `status` (ASC) - for filtering by order status
- `createdAt` (DESC) - for sorting by order date
- `total` (ASC) - for order value queries
- `customerEmail` (ASC) - for order lookup by email

### Composite Indexes
- `userId` (ASC), `createdAt` (DESC) - for user order history
- `status` (ASC), `createdAt` (DESC) - for admin order management
- `userId` (ASC), `status` (ASC), `createdAt` (DESC) - for user order filtering
- `createdAt` (DESC), `status` (ASC) - for general order queries

## Collection: wishlist
**Purpose**: User wishlist items

### Single Field Indexes
- `userId` (ASC) - for user's wishlist
- `productId` (ASC) - for product wishlist lookup
- `createdAt` (DESC) - for sorting wishlist items

### Composite Indexes
- `userId` (ASC), `createdAt` (DESC) - for user's wishlist with sorting

## Collection: admin_roles
**Purpose**: Admin role management

### Single Field Indexes
- `userId` (ASC) - for user role lookup
- `isActive` (ASC) - for filtering active admin roles
- `grantedAt` (DESC) - for sorting by grant date
- `expiresAt` (ASC) - for checking expired roles

### Composite Indexes
- `isActive` (ASC), `grantedAt` (DESC) - for active admin roles

## Collection: admin_activity
**Purpose**: Admin activity logging for audit trails

### Single Field Indexes
- `userId` (ASC) - for filtering by admin user
- `action` (ASC) - for filtering by action type
- `timestamp` (DESC) - for sorting by time
- `targetUserId` (ASC) - for filtering by target

### Composite Indexes
- `userId` (ASC), `timestamp` (DESC) - for user activity history
- `action` (ASC), `timestamp` (DESC) - for action-based queries

## Collection: notifications
**Purpose**: Push notifications and in-app notifications

### Single Field Indexes
- `userId` (ASC) - for user notifications
- `targetAudience` (ASC) - for broadcast notifications
- `isRead` (ASC) - for filtering read/unread
- `createdAt` (DESC) - for sorting by date
- `type` (ASC) - for filtering by notification type

### Composite Indexes
- `userId` (ASC), `isRead` (ASC), `createdAt` (DESC) - for user notification management
- `targetAudience` (ASC), `createdAt` (DESC) - for broadcast notifications

## Collection: reviews
**Purpose**: Product reviews and ratings

### Single Field Indexes
- `productId` (ASC) - for product reviews
- `userId` (ASC) - for user reviews
- `rating` (ASC) - for rating-based queries
- `createdAt` (DESC) - for sorting by date
- `isApproved` (ASC) - for filtering approved reviews

### Composite Indexes
- `productId` (ASC), `isApproved` (ASC), `createdAt` (DESC) - for product review display
- `userId` (ASC), `createdAt` (DESC) - for user review history

## How to Create Indexes

### Method 1: Firebase Console
1. Go to Firebase Console → Firestore Database
2. Navigate to Indexes tab
3. Create composite indexes manually based on the specifications above

### Method 2: Firebase CLI
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase project
firebase init firestore

# Deploy indexes (using firestore.indexes.json)
firebase deploy --only firestore:indexes
```

### Method 3: Automatic Index Creation
The app will automatically suggest creating indexes when composite queries are run. Monitor the Firebase Console for index creation prompts.

## Index Size Considerations

- Each index consumes storage space
- Too many indexes can slow down write operations
- Monitor index usage and remove unused indexes
- Consider using single-field indexes with `array-contains` for array fields

## Performance Tips

1. **Limit Query Results**: Always use `.limit()` for large collections
2. **Use Pagination**: Implement cursor-based pagination for large result sets
3. **Cache Frequently Accessed Data**: Use local caching for static data
4. **Monitor Query Performance**: Use Firebase Performance Monitoring
5. **Optimize for Read/Write Patterns**: Design indexes based on actual query patterns

## Security Considerations

- Indexes don't affect security rules
- Sensitive data in indexed fields is still protected by security rules
- Consider data privacy when creating indexes on personal information