import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'navigation/app_router.dart';
import 'services/storage_service.dart';
import 'services/api_service.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';
import 'utils/web_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configure web-specific settings
  WebConfig.configureApp();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize SharedPreferences
  await SharedPreferences.getInstance();
  
  // Initialize Storage Service
  await StorageService.init();
  
  // Initialize API Client
  ApiClient.init();
  
  runApp(
    const ProviderScope(
      child: VMSApp(),
    ),
  );
}

class VMSApp extends ConsumerWidget {
  const VMSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
