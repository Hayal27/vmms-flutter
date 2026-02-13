import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/material.dart';
import '../models/user.dart';
import '../utils/constants.dart';
import 'storage_service.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: AppConstants.apiBaseUrl)
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  // Authentication
  @POST('/auth/login')
  Future<ApiResponse<LoginResponse>> login(@Body() Map<String, dynamic> loginData);

  @POST('/auth/logout')
  Future<ApiResponse<Map<String, dynamic>>> logout();

  // Materials
  @GET('/materials')
  Future<ApiResponse<List<Material>>> getMaterials({
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('sortBy') String? sortBy,
    @Query('sortOrder') String? sortOrder,
    @Query('status') String? status,
  });

  @GET('/materials/{id}')
  Future<ApiResponse<Material>> getMaterial(@Path('id') String id);

  @POST('/materials')
  Future<ApiResponse<Material>> createMaterial(@Body() Map<String, dynamic> materialData);

  @PUT('/materials/{id}')
  Future<ApiResponse<Material>> updateMaterial(
    @Path('id') String id,
    @Body() Map<String, dynamic> materialData,
  );

  @DELETE('/materials/{id}')
  Future<void> deleteMaterial(@Path('id') String id);

  // Analytics
  @GET('/materials/analytics')
  Future<ApiResponse<MaterialAnalytics>> getMaterialAnalytics();

  // Users
  @GET('/users/profile')
  Future<ApiResponse<User>> getUserProfile();

  @PUT('/users/profile')
  Future<ApiResponse<User>> updateUserProfile(@Body() Map<String, dynamic> userData);
}

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? error;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.error,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      message: json['message'],
      error: json['error'],
    );
  }
}

class LoginResponse {
  final String token;
  final User user;

  LoginResponse({
    required this.token,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'],
      user: User.fromJson(json['user']),
    );
  }
}

class ApiClient {
  static late Dio _dio;
  static late ApiService _apiService;

  static void init() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      sendTimeout: AppConstants.apiTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors
    _dio.interceptors.add(AuthInterceptor());
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print(obj),
    ));
    _dio.interceptors.add(RetryInterceptor());

    _apiService = ApiService(_dio);
  }

  static ApiService get instance => _apiService;
}

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = StorageService.getUserToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired, logout user
      StorageService.clearAllData();
    }
    handler.next(err);
  }
}

class RetryInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err)) {
      try {
        final response = await _retry(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        // Retry failed, continue with original error
      }
    }
    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
           err.type == DioExceptionType.receiveTimeout ||
           err.type == DioExceptionType.sendTimeout ||
           (err.response?.statusCode != null && err.response!.statusCode! >= 500);
  }

  Future<Response> _retry(RequestOptions requestOptions) async {
    final dio = Dio();
    dio.options = requestOptions.copyWith() as BaseOptions;
    
    for (int i = 0; i < AppConstants.maxRetries; i++) {
      try {
        await Future.delayed(AppConstants.retryDelay * (i + 1));
        return await dio.request(
          requestOptions.path,
          data: requestOptions.data,
          queryParameters: requestOptions.queryParameters,
          options: Options(
            method: requestOptions.method,
            headers: requestOptions.headers,
          ),
        );
      } catch (e) {
        if (i == AppConstants.maxRetries - 1) rethrow;
      }
    }
    throw Exception('Max retries exceeded');
  }
}
