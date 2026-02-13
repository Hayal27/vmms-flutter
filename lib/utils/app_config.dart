import 'constants.dart';

class AppConfig {
  static const String _prodApiUrl = 'https://cpanel.startechaigroup.com:3001/api';
  static const String _devApiUrl = 'http://localhost:3001/api';
  static const String _stagingApiUrl = 'http://localhost:5000/api';
  
  // Environment detection
  static bool get isProduction => const bool.fromEnvironment('dart.vm.product');
  static bool get isDebug => !isProduction;
  
  // API Configuration based on environment and memories
  static String get apiBaseUrl {
    // Based on memory about production setup on cpanel.startechaigroup.com:3001
    if (isProduction) {
      return _prodApiUrl;
    } else {
      // For development, use the staging API or local if available
      return _stagingApiUrl;
    }
  }
  
  // WebSocket URL
  static String get websocketUrl {
    if (isProduction) {
      return 'wss://cpanel.startechaigroup.com:3001/ws';
    } else {
      return 'ws://localhost:5000';
    }
  }
  
  // Database configuration info (for debugging)
  static Map<String, String> get databaseInfo => {
    'production_host': 'cpanel.startechaigroup.com',
    'production_port': '3001',
    'database_name': 'starteut_vmm', // Based on memory about database access
    'database_user': 'starteut_vmms', // Based on memory about database user
    'note': 'Ensure database permissions are properly configured'
  };
  
  // Port configuration (addressing the port consistency issue from memory)
  static Map<String, dynamic> get portConfig => {
    'production_port': 3001, // Should match .env.production
    'development_port': 3001,
    'websocket_port': 5000,
    'note': 'Ensure server.js uses PORT from environment variables, not hardcoded 5001'
  };
  
  // Feature flags
  static bool get enableOfflineMode => true;
  static bool get enablePushNotifications => true;
  static bool get enableAnalytics => true;
  static bool get enableCrashReporting => isProduction;
  
  // Timeout configurations
  static Duration get apiTimeout => AppConstants.apiTimeout;
  static Duration get retryDelay => AppConstants.retryDelay;
  static int get maxRetries => AppConstants.maxRetries;
  
  // Security configurations
  static bool get enableSSLPinning => isProduction;
  static bool get enableCertificateValidation => isProduction;
  
  // Logging configuration
  static bool get enableVerboseLogging => isDebug;
  static bool get enableNetworkLogging => isDebug;
  
  // Cache configuration
  static Duration get cacheTimeout => const Duration(minutes: 5);
  static int get maxCacheSize => 50; // MB
  
  // UI Configuration
  static bool get enableAnimations => true;
  static bool get enableHapticFeedback => true;
  
  // Development helpers
  static Map<String, dynamic> get debugInfo => {
    'environment': isProduction ? 'production' : 'development',
    'api_url': apiBaseUrl,
    'websocket_url': websocketUrl,
    'ssl_enabled': enableSSLPinning,
    'verbose_logging': enableVerboseLogging,
    'database_info': databaseInfo,
    'port_config': portConfig,
  };
  
  // Troubleshooting info based on memories
  static Map<String, String> get troubleshootingInfo => {
    'port_issue': 'If getting EADDRINUSE error, ensure server.js uses process.env.PORT (3001) not hardcoded 5001',
    'database_issue': 'If getting database access denied, check permissions for user starteut_vmms on database starteut_vmm',
    'api_endpoint': 'Production API should be accessible at cpanel.startechaigroup.com:3001',
    'ssl_note': 'May need to configure SSL/TLS settings for production domain',
  };
}
