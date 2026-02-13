class AppConstants {
  // App Info
  static const String appName = 'VMMS - Ethiopian IT Park';
  static const String appVersion = '1.0.0';
  static const String organization = 'Ethiopian IT Park Corporation (EITPC)';
  
  // API Configuration - Dynamic based on environment
  // Production: cpanel.startechaigroup.com:3001 (based on deployment setup)
  // Development: vmms.api.wingtechai.com (staging)
  static const String apiBaseUrl = 'http://localhost:5000/api';
  static const String websocketUrl = 'ws://localhost:5000';
  
  // Production API endpoint (from memories about deployment)
  static const String prodApiBaseUrl = 'https://cpanel.startechaigroup.com:3001/api';
  static const String prodWebsocketUrl = 'wss://cpanel.startechaigroup.com:3001/ws';
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 15);
  static const Duration retryDelay = Duration(seconds: 2);
  static const int maxRetries = 3;
  
  // Storage Keys
  static const String userTokenKey = 'userToken';
  static const String userDataKey = 'userData';
  static const String userStationIdKey = 'userStationId';
  static const String loginAttemptCountKey = 'login_attempt_count';
  static const String lastLoginAttemptKey = 'last_login_attempt';
  
  // Material Status
  static const List<String> materialStatuses = [
    'pending',
    'approved',
    'rejected',
    'in_transit',
    'delivered',
    'checked_out',
    'returned',
    'overdue',
    'damaged',
    'lost'
  ];
  
  // Material Categories
  static const List<String> materialCategories = [
    'Electronics',
    'IT Equipment',
    'Office Equipment',
    'Infrastructure',
    'Research Equipment',
    'Furniture',
    'Documents',
    'Raw Materials',
    'Tools',
    'Safety Equipment'
  ];
  
  // User Roles
  static const Map<int, String> userRoles = {
    1: 'Admin',
    2: 'Tenant',
    3: 'Tenant Manager',
    4: 'Tenant Staff',
    5: 'Gate Security',
    6: 'Receptionist',
    7: 'Visitor',
    8: 'Material Handler',
    9: 'Internal Security',
  };
  
  // Ethiopian IT Park Buildings
  static const List<Map<String, dynamic>> buildings = [
    {
      'id': 'b1',
      'name': 'IT Service Center Building 1',
      'description': 'Main technology office space for IT and software companies',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor', '3rd Floor', '4th Floor']
    },
    {
      'id': 'b2',
      'name': 'IT Service Center Building 2',
      'description': 'Advanced workspace for technology service providers',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor', '3rd Floor', '4th Floor']
    },
    {
      'id': 'b3',
      'name': 'BPO Building',
      'description': 'Dedicated for Business Process Outsourcing and call center tenants',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor', '3rd Floor']
    },
    {
      'id': 'b4',
      'name': 'Incubation Center',
      'description': 'Startup incubation and innovation support building',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor']
    },
    {
      'id': 'b5',
      'name': 'Research & Development Center',
      'description': 'Houses R&D and innovation-driven companies',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor', '3rd Floor']
    }
  ];
}
