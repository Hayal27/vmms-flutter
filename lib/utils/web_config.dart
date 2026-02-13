import 'dart:html' as html;
import 'package:flutter/foundation.dart';

class WebConfig {
  static void configureApp() {
    if (kIsWeb) {
      // Configure web-specific settings
      _configureCORS();
      _configureWebSecurity();
    }
  }

  static void _configureCORS() {
    // Add CORS headers for web requests
    if (kIsWeb) {
      html.window.console.log('Configuring CORS for web...');
    }
  }

  static void _configureWebSecurity() {
    if (kIsWeb) {
      // Configure web security settings
      html.window.console.log('Configuring web security...');
    }
  }

  static String getWebApiUrl() {
    if (kIsWeb) {
      // For web, we might need to use a proxy or configure CORS
      final currentUrl = html.window.location.href;
      if (currentUrl.contains('localhost') || currentUrl.contains('127.0.0.1')) {
        // Development
        return 'http://localhost:5000/api';
      } else {
        // Production web deployment
        return 'https://cpanel.startechaigroup.com:3001/api';
      }
    }
    return 'http://localhost:5000/api';
  }

  static Map<String, String> getWebHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization, X-Requested-With',
    };
  }
}
