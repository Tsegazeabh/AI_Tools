# Admin Dashboard Documentation

## How Admin and Regular Users are Differentiated

### 1. User Role System
- **UserRole Enum**: Users have a `UserRole` enum with two values:
  - `UserRole.user` - Regular user (default)
  - `UserRole.admin` - Administrator user

### 2. Admin Assignment
- **First User Rule**: The first user to register in the system automatically becomes an admin
- **Location**: `lib/data/repositories/user_repository.dart` - `createUser()` method
- **Code**:
  ```dart
  // Check if this is the first user - make them admin
  final allUsers = await _userDao.findAll();
  final isFirstUser = allUsers.isEmpty;
  
  final user = UserModel(
    // ... other fields
    role: isFirstUser ? UserRole.admin : UserRole.user,
  );
  ```

### 3. Admin Status Check
- **Provider**: `isAdminProvider` in `lib/presentation/providers/auth_provider.dart`
- **Logic**: Checks if the current logged-in user has `role == UserRole.admin`
- **Code**:
  ```dart
  final isAdminProvider = FutureProvider<bool>((ref) async {
    final authService = ref.watch(authServiceProvider);
    final userId = await authService.getCurrentUserId();
    if (userId == null) return false;
    final user = await authService.getCurrentUser();
    return user?.isAdmin ?? false;
  });
  ```

### 4. User Model Helper
- **Property**: `isAdmin` getter in `UserModel`
- **Code**: `bool get isAdmin => role == UserRole.admin;`

## Admin Dashboard Features

### 1. Admin Dashboard Screen (`/admin`)
- **Location**: `lib/presentation/screens/admin/admin_dashboard_screen.dart`
- **Features**:
  - Grid view with three management cards:
    - Categories Management
    - AI Tools Management
    - Users Management
  - Access control: Only visible to admin users
  - Route protection: Redirects non-admin users to home

### 2. Categories Management (`/admin/categories`)
- **Location**: `lib/presentation/screens/admin/categories_management_screen.dart`
- **Features**:
  - View all categories
  - Add new categories
  - Edit categories (placeholder)
  - Delete categories with confirmation
  - Access control: Admin only

### 3. AI Tools Management (`/admin/tools`)
- **Location**: `lib/presentation/screens/admin/tools_management_screen.dart`
- **Features**:
  - View all AI tools
  - Search tools by name
  - Add new tools
  - Edit existing tools
  - Delete tools with confirmation
  - Access control: Admin only

### 4. Users Management (`/admin/users`)
- **Location**: `lib/presentation/screens/admin/users_management_screen.dart`
- **Features**:
  - View all registered users
  - Search users by username or email
  - View user roles (admin/user badges)
  - Edit user details and roles
  - Delete users with confirmation
  - Access control: Admin only

## Access Control Implementation

### 1. Route-Level Protection
- **Location**: `lib/presentation/routes/app_router.dart`
- **Routes Protected**:
  - `/admin` - Admin dashboard
  - `/admin/categories` - Categories management
  - `/admin/tools` - Tools management
  - `/admin/users` - Users management
  - `/categories/add` - Add category
  - `/tools/add` - Add tool
  - `/tools/edit/:id` - Edit tool

### 2. UI-Level Protection
- **Admin Button**: Only visible in Home screen AppBar for admin users
- **Add Buttons**: FloatingActionButtons for adding categories/tools only visible to admins
- **Edit/Delete Buttons**: Only visible in admin management screens

### 3. Provider Invalidation
- When user logs in/out, `isAdminProvider` is invalidated to refresh admin status
- This ensures the UI updates immediately when admin status changes

## How to Access Admin Dashboard

1. **Register as First User**: The first user to register automatically becomes admin
2. **Login**: Login with admin credentials
3. **Access Dashboard**: Click the admin icon (shield) in the Home screen AppBar
4. **Alternative**: Navigate directly to `/admin` (will redirect if not admin)

## User Permissions Summary

### Unregistered Users
- ✅ View categories
- ✅ View AI tools
- ✅ Search tools
- ✅ View tool details
- ✅ Access favorites (non-persistent)
- ❌ Edit/Delete anything
- ❌ Access admin dashboard
- ❌ Add categories/tools

### Registered Regular Users
- ✅ All unregistered user permissions
- ✅ Persistent favorites
- ✅ Recent views tracking
- ❌ Edit/Delete anything
- ❌ Access admin dashboard
- ❌ Add categories/tools

### Admin Users
- ✅ All regular user permissions
- ✅ Access admin dashboard
- ✅ Add/Edit/Delete categories
- ✅ Add/Edit/Delete AI tools
- ✅ View/Edit/Delete users
- ✅ Manage user roles


