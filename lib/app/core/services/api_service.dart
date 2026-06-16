import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/exceptions/app_exception.dart';
import 'package:carwash/app/core/exceptions/network_exception.dart';
import 'package:carwash/app/core/exceptions/not_found_exception.dart';
import 'package:carwash/app/core/exceptions/server_exception.dart';
import 'package:carwash/app/core/exceptions/unauthorized_exception.dart';
import 'package:carwash/app/core/services/storage_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart' hide Response;

class ApiService extends GetxService {
  late final Dio _dio;

  /// Initializes the shared Dio client with auth-aware interceptors.
  Future<ApiService> init() async {
    final StorageService storageService = Get.find<StorageService>();
    final String baseUrl = _resolveBaseUrl();

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: <String, String>{
          'apikey': dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          final String? token = storageService.read('access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          Helpers.logger.i(
            'API [${options.method} ${options.path}] request: '
            'query=${options.queryParameters} body=${options.data}',
          );
          handler.next(options);
        },
        onResponse:
            (Response<dynamic> response, ResponseInterceptorHandler handler) {
              Helpers.logger.i(
                'API [${response.requestOptions.method} ${response.requestOptions.path}] '
                'response: ${response.data}',
              );
              handler.next(response);
            },
        onError: (DioException error, ErrorInterceptorHandler handler) {
          Helpers.logApiError(
            source:
                '${error.requestOptions.method} ${error.requestOptions.path}',
            error: error,
            stackTrace: error.stackTrace,
          );
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              error: _mapException(error),
              response: error.response,
              type: error.type,
            ),
          );
        },
      ),
    );

    return this;
  }

  /// Performs a GET request using the shared API client.
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? params,
    Map<String, String>? headers,
  }) {
    return _dio.get<T>(
      _normalizePath(path),
      queryParameters: params,
      options: _options(headers),
    );
  }

  /// Performs a POST request using the shared API client.
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? params,
    Map<String, String>? headers,
  }) {
    return _dio.post<T>(
      _normalizePath(path),
      data: data,
      queryParameters: params,
      options: _options(headers),
    );
  }

  /// Performs a PUT request using the shared API client.
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? params,
    Map<String, String>? headers,
  }) {
    return _dio.put<T>(
      _normalizePath(path),
      data: data,
      queryParameters: params,
      options: _options(headers),
    );
  }

  /// Performs a PATCH request using the shared API client.
  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? params,
    Map<String, String>? headers,
  }) {
    return _dio.patch<T>(
      _normalizePath(path),
      data: data,
      queryParameters: params,
      options: _options(headers),
    );
  }

  /// Performs a DELETE request using the shared API client.
  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? params,
    Map<String, String>? headers,
  }) {
    return _dio.delete<T>(
      _normalizePath(path),
      data: data,
      queryParameters: params,
      options: _options(headers),
    );
  }

  AppException _mapException(DioException error) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return const NetworkException(AppStrings.genericError);
    }

    switch (error.response?.statusCode) {
      case 401:
      case 403:
        return const UnauthorizedException(AppStrings.loginError);
      case 404:
        return const NotFoundException(AppStrings.emptyMessage);
      default:
        return const ServerException(AppStrings.genericError);
    }
  }

  String _resolveBaseUrl() {
    final String explicitRestUrl =
        dotenv.env['SUPABASE_REST_URL']?.trim() ?? '';
    if (explicitRestUrl.isNotEmpty) {
      return _normalizeBaseUrl(explicitRestUrl);
    }
    final String supabaseUrl = dotenv.env['SUPABASE_URL']?.trim() ?? '';
    if (supabaseUrl.isEmpty) {
      return '';
    }
    return _normalizeBaseUrl(
      '${supabaseUrl.replaceFirst(RegExp(r'/+$'), '')}/rest/v1',
    );
  }

  String _normalizeBaseUrl(String url) {
    return '${url.replaceFirst(RegExp(r'/+$'), '')}/';
  }

  String _normalizePath(String path) {
    return path.replaceFirst(RegExp(r'^/+'), '');
  }

  Options? _options(Map<String, String>? headers) {
    if (headers == null || headers.isEmpty) {
      return null;
    }
    return Options(headers: headers);
  }
}
