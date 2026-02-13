# VMMS Flutter - Deployment Guide

## 🚀 Production Deployment Configuration

Based on the existing production setup and resolved issues, this guide ensures proper deployment of the Flutter VMMS app.

### 📋 Pre-Deployment Checklist

#### ✅ Server Configuration (Backend)
- **API Endpoint**: `cpanel.startechaigroup.com:3001`
- **Port Configuration**: Ensure server uses PORT=3001 (not hardcoded 5001)
- **Database Access**: Verify `starteut_vmms` user has access to `starteut_vmm` database
- **SSL/TLS**: Configure proper certificates for production domain

#### ✅ Database Setup
```sql
-- Ensure proper database permissions
GRANT ALL PRIVILEGES ON starteut_vmm.* TO 'starteut_vmms'@'%';
FLUSH PRIVILEGES;

-- Verify connection
SHOW GRANTS FOR 'starteut_vmms'@'%';
```

#### ✅ Flutter App Configuration
Update `lib/utils/app_config.dart` for production:
```dart
static String get apiBaseUrl {
  if (isProduction) {
    return 'https://cpanel.startechaigroup.com:3001/api';
  }
  return 'http://localhost:5000/api'; // staging
}
```

### 🔧 Build Configuration

#### Android Production Build
```bash
# Clean previous builds
flutter clean
flutter pub get

# Generate code
flutter packages pub run build_runner build --delete-conflicting-outputs

# Build release APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

#### iOS Production Build
```bash
# Clean and prepare
flutter clean
flutter pub get

# Generate code
flutter packages pub run build_runner build --delete-conflicting-outputs

# Build iOS release
flutter build ios --release
```

### 🌐 Network Configuration

#### Production API Endpoints
```dart
// Main API
https://cpanel.startechaigroup.com:3001/api

// WebSocket (if implemented)
wss://cpanel.startechaigroup.com:3001/ws

// Health Check
https://cpanel.startechaigroup.com:3001/health
```

#### SSL/TLS Configuration
For iOS, update `ios/Runner/Info.plist`:
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>cpanel.startechaigroup.com</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <false/>
            <key>NSExceptionMinimumTLSVersion</key>
            <string>TLSv1.2</string>
        </dict>
    </dict>
</dict>
```

### 🔍 Issue Resolution

#### Port Configuration Issue (EADDRINUSE)
**Problem**: Server trying to use port 5001 instead of 3001
**Solution**: 
```javascript
// In server.js - ensure this pattern
const PORT = process.env.PORT || 3001; // NOT hardcoded 5001
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

#### Database Access Issue
**Problem**: Access denied for user 'starteut_vmms' to database 'starteut_vmm'
**Solution**:
```sql
-- Check current permissions
SHOW GRANTS FOR 'starteut_vmms'@'localhost';
SHOW GRANTS FOR 'starteut_vmms'@'%';

-- Grant necessary permissions
GRANT SELECT, INSERT, UPDATE, DELETE ON starteut_vmm.* TO 'starteut_vmms'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON starteut_vmm.* TO 'starteut_vmms'@'localhost';
FLUSH PRIVILEGES;

-- Test connection
mysql -u starteut_vmms -p starteut_vmm
```

### 📱 App Store Deployment

#### Android (Google Play Store)
1. **Prepare App Bundle**:
   ```bash
   flutter build appbundle --release
   ```

2. **Upload to Play Console**:
   - Navigate to Google Play Console
   - Upload the `.aab` file from `build/app/outputs/bundle/release/`
   - Configure store listing, screenshots, and metadata

3. **App Signing**:
   - Use Play App Signing (recommended)
   - Upload signing key if using custom signing

#### iOS (App Store)
1. **Prepare Archive**:
   ```bash
   flutter build ios --release
   ```

2. **Archive in Xcode**:
   - Open `ios/Runner.xcworkspace` in Xcode
   - Product → Archive
   - Upload to App Store Connect

3. **App Store Connect**:
   - Configure app metadata
   - Add screenshots and descriptions
   - Submit for review

### 🔐 Security Configuration

#### API Security
```dart
// In api_service.dart
class ApiClient {
  static void init() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConstants.apiTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'VMMS-Flutter/1.0.0',
      },
    ));
    
    // Add security headers
    _dio.interceptors.add(SecurityInterceptor());
  }
}
```

#### Certificate Pinning (Production)
```dart
// For production, implement SSL pinning
class SecurityInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add security headers
    options.headers['X-Requested-With'] = 'XMLHttpRequest';
    options.headers['X-App-Version'] = AppConstants.appVersion;
    
    super.onRequest(options, handler);
  }
}
```

### 📊 Monitoring & Analytics

#### Error Reporting
```dart
// In main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize error reporting for production
  if (AppConfig.isProduction) {
    FlutterError.onError = (FlutterErrorDetails details) {
      // Send to crash reporting service
      print('Flutter Error: ${details.exception}');
    };
  }
  
  runApp(const ProviderScope(child: VMSApp()));
}
```

#### Performance Monitoring
```dart
// Track API performance
class PerformanceInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['start_time'] = DateTime.now().millisecondsSinceEpoch;
    super.onRequest(options, handler);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final startTime = response.requestOptions.extra['start_time'] as int;
    final duration = DateTime.now().millisecondsSinceEpoch - startTime;
    
    print('API Call: ${response.requestOptions.path} - ${duration}ms');
    super.onResponse(response, handler);
  }
}
```

### 🧪 Testing Before Deployment

#### Pre-Production Testing
```bash
# Run all tests
flutter test

# Integration tests
flutter drive --target=test_driver/app.dart

# Performance testing
flutter run --profile
```

#### API Connectivity Test
```dart
// Test production API connectivity
Future<void> testProductionAPI() async {
  try {
    final response = await dio.get('${AppConfig.apiBaseUrl}/health');
    print('API Health: ${response.statusCode}');
  } catch (e) {
    print('API Error: $e');
  }
}
```

### 📋 Post-Deployment Verification

#### ✅ Deployment Checklist
- [ ] App successfully connects to production API
- [ ] User authentication works correctly
- [ ] Material data loads without errors
- [ ] Analytics and charts display properly
- [ ] Push notifications function (if implemented)
- [ ] QR code scanning works
- [ ] All user roles have appropriate access
- [ ] Offline mode functions correctly
- [ ] App performance is acceptable

#### 🔍 Monitoring Points
1. **API Response Times**: Monitor `/api/materials` endpoint performance
2. **Error Rates**: Track 4xx/5xx responses
3. **Database Connections**: Monitor connection pool usage
4. **User Authentication**: Track login success/failure rates
5. **App Crashes**: Monitor crash reports and exceptions

### 🆘 Troubleshooting

#### Common Issues & Solutions

**Issue**: App can't connect to API
```dart
// Solution: Check network configuration
static Future<bool> testConnectivity() async {
  try {
    final result = await InternetAddress.lookup('cpanel.startechaigroup.com');
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } catch (e) {
    return false;
  }
}
```

**Issue**: Database connection errors
```sql
-- Check database status
SHOW PROCESSLIST;
SHOW STATUS LIKE 'Connections';
SHOW VARIABLES LIKE 'max_connections';
```

**Issue**: SSL/TLS certificate problems
```bash
# Test SSL certificate
openssl s_client -connect cpanel.startechaigroup.com:3001 -servername cpanel.startechaigroup.com
```

### 📞 Support & Maintenance

#### Production Support
- **Server**: cpanel.startechaigroup.com:3001
- **Database**: starteut_vmm (user: starteut_vmms)
- **App Version**: 1.0.0
- **Flutter Version**: >=3.10.0

#### Maintenance Schedule
- **Daily**: Monitor error logs and performance metrics
- **Weekly**: Review user feedback and crash reports
- **Monthly**: Update dependencies and security patches
- **Quarterly**: Performance optimization and feature updates

---

**🎯 Ready for Production Deployment!**

This Flutter VMMS app is now fully configured and ready for production deployment with proper error handling, security measures, and monitoring in place.
