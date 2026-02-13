import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class StorageService {
  static late SharedPreferences _prefs;
  
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  // User Token
  static Future<void> saveUserToken(String token) async {
    await _prefs.setString(AppConstants.userTokenKey, token);
  }
  
  static String? getUserToken() {
    return _prefs.getString(AppConstants.userTokenKey);
  }
  
  static Future<void> removeUserToken() async {
    await _prefs.remove(AppConstants.userTokenKey);
  }
  
  // User Data
  static Future<void> saveUserData(User user) async {
    final userJson = jsonEncode(user.toJson());
    await _prefs.setString(AppConstants.userDataKey, userJson);
  }
  
  static User? getUserData() {
    final userJson = _prefs.getString(AppConstants.userDataKey);
    if (userJson != null) {
      try {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        return User.fromJson(userMap);
      } catch (e) {
        print('Error parsing user data: $e');
        return null;
      }
    }
    return null;
  }
  
  static Future<void> removeUserData() async {
    await _prefs.remove(AppConstants.userDataKey);
  }
  
  // User Station ID
  static Future<void> saveUserStationId(String stationId) async {
    await _prefs.setString(AppConstants.userStationIdKey, stationId);
  }
  
  static String? getUserStationId() {
    return _prefs.getString(AppConstants.userStationIdKey);
  }
  
  static Future<void> removeUserStationId() async {
    await _prefs.remove(AppConstants.userStationIdKey);
  }
  
  // Login Attempts
  static Future<void> saveLoginAttemptCount(int count) async {
    await _prefs.setInt(AppConstants.loginAttemptCountKey, count);
  }
  
  static int getLoginAttemptCount() {
    return _prefs.getInt(AppConstants.loginAttemptCountKey) ?? 0;
  }
  
  static Future<void> saveLastLoginAttempt(DateTime dateTime) async {
    await _prefs.setString(AppConstants.lastLoginAttemptKey, dateTime.toIso8601String());
  }
  
  static DateTime? getLastLoginAttempt() {
    final dateString = _prefs.getString(AppConstants.lastLoginAttemptKey);
    if (dateString != null) {
      try {
        return DateTime.parse(dateString);
      } catch (e) {
        return null;
      }
    }
    return null;
  }
  
  // Clear All Data
  static Future<void> clearAllData() async {
    await Future.wait([
      removeUserToken(),
      removeUserData(),
      removeUserStationId(),
      _prefs.remove(AppConstants.loginAttemptCountKey),
      _prefs.remove(AppConstants.lastLoginAttemptKey),
    ]);
  }
  
  // Check if user is logged in
  static bool isLoggedIn() {
    final token = getUserToken();
    final userData = getUserData();
    return token != null && userData != null;
  }
}
