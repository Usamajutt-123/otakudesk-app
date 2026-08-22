import 'package:dio/dio.dart';

import '../config.dart';
import 'local_store.dart';

/// A thrown [ApiException] carries a user-friendly message for the UI.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// HTTP client for the OTAKUDESK public API.
class ApiClient {
  ApiClient._(this._dio);

  final Dio _dio;

  static ApiClient create({String? baseUrl}) {
    final resolved = (baseUrl ?? LocalStore.instance.apiBaseUrl).replaceAll(RegExp(r'/+$'), '');
    final dio = Dio(BaseOptions(
      baseUrl: '$resolved/api/v1',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ));
    return ApiClient._(dio);
  }

  /// Perform a GET and unwrap the `{ok, ...}` envelope. Throws [ApiException]
  /// on any error so callers can surface a clean message.
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    try {
      final res = await _dio.get<dynamic>(path, queryParameters: query);
      final data = res.data;
      if (data is Map && data['ok'] == true) {
        return data;
      }
      final msg = (data is Map && data['error'] != null) ? '${data['error']}' : 'Unexpected response';
      throw ApiException(msg, statusCode: res.statusCode);
    } on DioException catch (e) {
      throw _map(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Something went wrong: $e');
    }
  }

  ApiException _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException('Could not reach the server. Check your connection.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final msg = (data is Map && data['error'] != null) ? '${data['error']}' : 'Server error';
        if (status == 429) return const ApiException('Too many requests. Slow down a little.');
        return ApiException(msg, statusCode: status);
      default:
        return const ApiException('Network error. Please try again.');
    }
  }
}
