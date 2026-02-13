# VMMS Flutter - Ethiopian IT Park Corporation

A comprehensive Visitor & Material Management System built with Flutter for Ethiopian IT Park Corporation (EITPC).

## 🏢 About

This Flutter application is a complete conversion of the React Native VMMS mobile app, providing a modern, cross-platform solution for managing visitors and materials at the Ethiopian IT Park. The app serves multiple user roles including administrators, security personnel, receptionists, and visitors.

## ✨ Features

### 🏠 Dashboard & Analytics
- **Real-time Material Analytics**: Comprehensive overview of material status, approvals, and trends
- **KPI Monitoring**: Track total materials, pending approvals, and daily entries
- **Status Breakdown**: Visual charts showing material distribution by status
- **Top Companies**: Analytics of most active companies by material count

### 📦 Material Management
- **Material Registration**: Guest material registration with approval workflow
- **Material Tracking**: Complete lifecycle tracking from entry to delivery
- **QR Code Integration**: Generate and scan QR codes for material verification
- **Approval Workflow**: Multi-level approval system with role-based permissions

### 👥 User Management
- **Role-Based Access**: Support for 9 different user roles with specific permissions
- **User Authentication**: Secure login with token-based authentication
- **Profile Management**: User profile viewing and basic settings

### 📊 Reports & Analytics
- **Comprehensive Reports**: Material trends, status distributions, and performance metrics
- **Visual Charts**: Interactive charts using FL Chart for data visualization
- **Date Range Filtering**: Customizable reporting periods
- **Export Capabilities**: Generate reports for different time periods

### 🔔 Notifications & Real-time Updates
- **Push Notifications**: Real-time alerts for material status changes
- **Approval Inbox**: Dedicated screen for pending approvals
- **Activity Feed**: Recent activity tracking and notifications

## 🏗️ Architecture

### State Management
- **Riverpod**: Modern state management solution for Flutter
- **Provider Pattern**: Clean separation of business logic and UI

### Network Layer
- **Dio**: HTTP client with interceptors for authentication and retry logic
- **Retrofit**: Type-safe API client generation
- **Error Handling**: Comprehensive error handling with retry mechanisms

### Data Layer
- **Shared Preferences**: Local storage for user preferences and cache
- **Hive**: Local database for offline data storage
- **JSON Serialization**: Automatic model serialization/deserialization

### UI/UX
- **Material Design 3**: Modern Material Design components
- **Custom Theme**: Ethiopian IT Park Corporation brand colors and styling
- **Responsive Design**: Adaptive layouts for different screen sizes
- **Accessibility**: Full accessibility support with screen readers

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.10.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd vmms_flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Configuration

#### API Configuration
Update the API base URL in `lib/utils/constants.dart`:
```dart
static const String apiBaseUrl = 'https://your-api-endpoint.com/api';
```

#### Environment Setup
The app supports different environments. Configure your API endpoints based on your deployment:

- **Development**: Local development server
- **Staging**: Testing environment  
- **Production**: Live server (cpanel.startechaigroup.com:3001)

## 📱 Screens Overview

### Authentication
- **Login Screen**: Secure authentication with username/password
- **Logout**: Clear session data and return to login

### Main Navigation
- **Home Screen**: Dashboard with analytics and quick stats
- **Materials List**: Browse and search all materials
- **Material Dashboard**: Detailed analytics and charts
- **Approval Inbox**: Pending approvals management
- **Reports**: Comprehensive reporting and analytics
- **Profile**: User information and app settings

### Material Management
- **Guest Registration**: Register new materials for approval
- **Material Details**: View complete material information
- **Status Tracking**: Real-time status updates

## 🎨 Design System

### Colors (Ethiopian IT Park Brand)
- **Primary Teal**: `#0C7C92` - Main brand color
- **Light Teal**: `#6EC9C4` - Secondary brand color  
- **Navy Blue**: `#16284F` - Accent color
- **Accent Blue**: `#00d4ff` - Highlight color

### Typography
- **Font Family**: Inter (Primary), Roboto (Secondary)
- **Font Weights**: Regular (400), Medium (500), SemiBold (600), Bold (700)

### Components
- **Cards**: Rounded corners (12px), subtle shadows
- **Buttons**: Material Design 3 styling with brand colors
- **Forms**: Consistent input styling with validation
- **Charts**: Interactive charts with brand color scheme

## 🔧 Development

### Code Generation
The app uses code generation for:
- **JSON Serialization**: `json_serializable`
- **API Clients**: `retrofit_generator`  
- **Local Storage**: `hive_generator`

Run code generation:
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### Testing
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

### Building

#### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

## 🌐 API Integration

### Authentication
- **Login**: POST `/auth/login`
- **Logout**: POST `/auth/logout`
- **Token Refresh**: Automatic token refresh with interceptors

### Materials API
- **Get Materials**: GET `/materials` with pagination and filtering
- **Create Material**: POST `/materials`
- **Update Material**: PUT `/materials/{id}`
- **Get Analytics**: GET `/materials/analytics`

### Error Handling
- **Network Errors**: Automatic retry with exponential backoff
- **Authentication Errors**: Automatic logout on 401 responses
- **Timeout Handling**: 15-second timeout with retry mechanism

## 🔒 Security

### Authentication
- **JWT Tokens**: Secure token-based authentication
- **Token Storage**: Secure storage using SharedPreferences
- **Auto Logout**: Automatic logout on token expiration

### Data Protection
- **Input Validation**: Comprehensive form validation
- **SQL Injection Prevention**: Parameterized queries
- **XSS Protection**: Input sanitization

## 🚀 Deployment

### Production Configuration
Based on the memories about your production setup:

1. **API Endpoint**: Configure for `cpanel.startechaigroup.com:3001`
2. **Database**: Ensure proper database permissions for `starteut_vmms` user
3. **Port Configuration**: Verify port consistency (3001 vs 5001 issue resolution)

### Environment Variables
```dart
// Production
static const String apiBaseUrl = 'https://cpanel.startechaigroup.com:3001/api';

// Development  
static const String apiBaseUrl = 'http://localhost:3001/api';
```

## 📋 User Roles & Permissions

1. **Admin** (Role ID: 1): Full system access
2. **Tenant** (Role ID: 2): Basic tenant operations
3. **Tenant Manager** (Role ID: 3): Tenant administration
4. **Tenant Staff** (Role ID: 4): Limited tenant operations
5. **Gate Security** (Role ID: 5): Material verification and gate operations
6. **Receptionist** (Role ID: 6): Visitor and material reception
7. **Visitor** (Role ID: 7): Self-service operations
8. **Material Handler** (Role ID: 8): Material processing
9. **Internal Security** (Role ID: 9): Security oversight and notifications

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is proprietary software owned by Ethiopian IT Park Corporation. All rights reserved.

## 📞 Support

For technical support or questions:
- **Organization**: Ethiopian IT Park Corporation (EITPC)
- **System**: Visitor & Material Management System (VMMS)
- **Version**: 1.0.0

## 🔄 Migration from React Native

This Flutter app is a complete conversion of the original React Native VMMS mobile app, featuring:

### ✅ Converted Features
- ✅ Complete UI/UX conversion with Material Design 3
- ✅ All screens and navigation flows
- ✅ State management with Riverpod
- ✅ API integration with error handling and retry logic
- ✅ Local storage and caching
- ✅ Authentication and user management
- ✅ Material analytics and reporting
- ✅ Charts and data visualization
- ✅ Role-based access control
- ✅ Responsive design and theming

### 🎯 Improvements Over React Native Version
- **Better Performance**: Native Flutter performance
- **Consistent UI**: Material Design 3 across all platforms
- **Type Safety**: Full Dart type safety
- **Modern Architecture**: Clean architecture with Riverpod
- **Better Error Handling**: Comprehensive error handling and retry mechanisms
- **Improved Analytics**: Enhanced charts and visualizations
- **Code Generation**: Automatic model and API client generation

---

**Built with ❤️ for Ethiopian IT Park Corporation**
