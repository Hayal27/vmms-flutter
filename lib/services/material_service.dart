import 'package:dio/dio.dart';
import '../models/material.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'storage_service.dart';

class MaterialService {
  static final ApiService _apiService = ApiClient.instance;

  // Get all materials with pagination and filtering
  static Future<MaterialListResponse> getAllMaterials({
    int page = 1,
    int limit = 1000,
    String sortBy = 'created_at',
    String sortOrder = 'DESC',
    String? status,
  }) async {
    try {
      print('🔍 Fetching materials from API...');
      
      final token = StorageService.getUserToken();
      if (token == null) {
        print('❌ No authentication token found');
        return MaterialListResponse(
          success: false,
          data: [],
          message: 'No authentication token found',
        );
      }

      final response = await _apiService.getMaterials(
        page: page,
        limit: limit,
        sortBy: sortBy,
        sortOrder: sortOrder,
        status: status,
      );

      print('📊 API Response: ${response.success}, Data length: ${response.data?.length ?? 0}');

      if (response.success && response.data != null) {
        final materials = response.data!;
        print('✅ Successfully fetched ${materials.length} materials');
        
        return MaterialListResponse(
          success: true,
          data: materials,
          message: response.message,
        );
      } else {
        print('❌ API returned error: ${response.message}');
        throw Exception(response.message ?? 'Failed to fetch materials');
      }
    } on DioException catch (e) {
      print('❌ Network error fetching materials: ${e.message}');
      
      String errorMessage = 'Unknown error';
      
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Request timeout - please check your connection';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Network error - please check your internet connection';
      } else if (e.response != null) {
        errorMessage = 'Server error: ${e.response!.statusCode}';
      } else {
        errorMessage = e.message ?? 'Network error';
      }
      
      return MaterialListResponse(
        success: false,
        data: [],
        message: errorMessage,
      );
    } catch (e) {
      print('❌ Error fetching materials: $e');
      return MaterialListResponse(
        success: false,
        data: [],
        message: e.toString(),
      );
    }
  }

  // Get material by ID
  static Future<Material?> getMaterialById(String materialId) async {
    try {
      final response = await _apiService.getMaterial(materialId);
      
      if (response.success && response.data != null) {
        return response.data;
      } else {
        throw Exception(response.message ?? 'Material not found');
      }
    } catch (e) {
      print('❌ Error fetching material details: $e');
      return null;
    }
  }

  // Get material analytics
  static Future<MaterialAnalytics> getMaterialAnalytics() async {
    try {
      print('🔄 Loading material analytics...');
      
      final token = StorageService.getUserToken();
      if (token == null) {
        print('❌ No authentication token found');
        return MaterialAnalytics.empty();
      }

      // Try to get analytics from API
      try {
        final response = await _apiService.getMaterialAnalytics();
        
        if (response.success && response.data != null) {
          print('✅ Analytics loaded successfully from API!');
          return response.data!;
        }
      } catch (e) {
        print('⚠️ Analytics API failed, calculating from materials...');
      }

      // Fallback: Calculate analytics from materials list
      final materialsResponse = await getAllMaterials();
      
      if (materialsResponse.success) {
        final analytics = calculateMaterialAnalytics(materialsResponse.data);
        print('✅ Analytics calculated from materials data!');
        return analytics;
      } else {
        print('❌ Failed to load materials for analytics');
        return MaterialAnalytics.empty();
      }
    } catch (e) {
      print('❌ Error loading material analytics: $e');
      return MaterialAnalytics.empty();
    }
  }

  // Calculate analytics from materials data
  static MaterialAnalytics calculateMaterialAnalytics(List<Material> materials) {
    print('🧮 Calculating analytics for ${materials.length} materials');
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 7));

    // Basic counts
    final totalMaterials = materials.length;
    final pendingApprovals = materials.where((m) => m.status == 'pending').length;
    final approvedMaterials = materials.where((m) => m.status == 'approved').length;
    final gustMaterials = materials.where((m) => m.isGuestEntry).length;
    
    print('📊 Basic counts: total=$totalMaterials, pending=$pendingApprovals, approved=$approvedMaterials, guest=$gustMaterials');
    
    // Time-based counts
    final todayEntries = materials.where((m) {
      final materialDate = DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day);
      return materialDate.isAtSameMomentAs(today) || materialDate.isAfter(today);
    }).length;
    
    final weeklyEntries = materials.where((m) {
      final materialDate = DateTime(m.createdAt.year, m.createdAt.month, m.createdAt.day);
      return materialDate.isAfter(weekAgo) || materialDate.isAtSameMomentAs(weekAgo);
    }).length;
    
    print('📅 Time-based counts: today=$todayEntries, weekly=$weeklyEntries');

    // Status breakdown
    final statusCount = <String, int>{};
    for (final material in materials) {
      statusCount[material.status] = (statusCount[material.status] ?? 0) + 1;
    }
    
    final statusBreakdown = statusCount.entries.map((entry) {
      return StatusBreakdown(
        status: entry.key,
        count: entry.value,
        percentage: totalMaterials > 0 ? (entry.value / totalMaterials * 100) : 0,
      );
    }).toList();

    // Top companies
    final companyCount = <String, int>{};
    for (final material in materials) {
      final company = material.displayCompany;
      companyCount[company] = (companyCount[company] ?? 0) + 1;
    }
    
    final topCompanies = companyCount.entries
        .map((entry) => TopCompany(name: entry.key, count: entry.value))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    
    final limitedTopCompanies = topCompanies.take(5).toList();

    // Entry & Dispense Analytics (simplified for now)
    final totalEntries = materials.length;
    final totalDispenses = 0; // Would need additional field in material model
    
    final todayEntryDispense = EntryDispenseData(
      entries: todayEntries,
      dispenses: 0,
    );
    
    final weeklyEntryDispense = EntryDispenseData(
      entries: weeklyEntries,
      dispenses: 0,
    );
    
    final entryDispenseRatio = totalDispenses > 0 ? totalEntries / totalDispenses : totalEntries.toDouble();

    // Recent activity
    final recentActivity = materials
        .take(10)
        .map((m) => RecentActivity(
              id: m.id,
              type: m.status,
              description: '${m.displayName} - ${m.status}',
              timestamp: m.createdAt,
            ))
        .toList();

    return MaterialAnalytics(
      totalMaterials: totalMaterials,
      pendingApprovals: pendingApprovals,
      approvedMaterials: approvedMaterials,
      gustMaterials: gustMaterials,
      todayEntries: todayEntries,
      weeklyEntries: weeklyEntries,
      totalEntries: totalEntries,
      totalDispenses: totalDispenses,
      todayEntryDispense: todayEntryDispense,
      weeklyEntryDispense: weeklyEntryDispense,
      entryDispenseRatio: entryDispenseRatio,
      statusBreakdown: statusBreakdown,
      topCompanies: limitedTopCompanies,
      recentActivity: recentActivity,
    );
  }

  // Create new material
  static Future<Material?> createMaterial(Map<String, dynamic> materialData) async {
    try {
      final response = await _apiService.createMaterial(materialData);
      
      if (response.success && response.data != null) {
        return response.data;
      } else {
        throw Exception(response.message ?? 'Failed to create material');
      }
    } catch (e) {
      print('❌ Error creating material: $e');
      return null;
    }
  }

  // Update material
  static Future<Material?> updateMaterial(String id, Map<String, dynamic> materialData) async {
    try {
      final response = await _apiService.updateMaterial(id, materialData);
      
      if (response.success && response.data != null) {
        return response.data;
      } else {
        throw Exception(response.message ?? 'Failed to update material');
      }
    } catch (e) {
      print('❌ Error updating material: $e');
      return null;
    }
  }

  // Delete material
  static Future<bool> deleteMaterial(String id) async {
    try {
      await _apiService.deleteMaterial(id);
      return true;
    } catch (e) {
      print('❌ Error deleting material: $e');
      return false;
    }
  }
}

class MaterialListResponse {
  final bool success;
  final List<Material> data;
  final String? message;

  MaterialListResponse({
    required this.success,
    required this.data,
    this.message,
  });
}
