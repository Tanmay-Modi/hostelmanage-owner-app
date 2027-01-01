import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_config.dart';
import 'api_exception.dart';
import '../l10n/l10n.dart';

/// Thin wrapper around Dio that knows the PG Management API's response
/// envelope — every success body is `{success, message?, data, pagination?}`,
/// so callers get the decoded body back and can just read `body['data']`.
class ApiClient {
  /// Fired once per 401 response, from wherever it happens to surface first
  /// — set by [SessionController] at startup so an expired/invalid token
  /// signs the owner out everywhere instead of only wherever a screen
  /// happens to have its own auth-error check.
  void Function()? onUnauthorized;

  /// Fired on a 402 (subscription lapsed / suspended / hostel deactivated —
  /// see [ApiException.isSubscriptionBlocked]) with the server's `code` and
  /// `message`, so [SessionController] can send the owner to the
  /// "subscription required" screen instead of every screen showing its own
  /// error card.
  void Function(String? code, String message)? onSubscriptionRequired;

  ApiClient({required Future<String?> Function() tokenProvider})
      : _tokenProvider = tokenProvider,
        _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            contentType: 'application/json',
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenProvider();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (kDebugMode) {
            debugPrint('[API →] ${options.method} ${options.uri}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            debugPrint('[API ←] ${response.statusCode} ${response.requestOptions.uri}');
          }
          handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            debugPrint('[API ✗] ${error.requestOptions.method} ${error.requestOptions.uri}');
            debugPrint('[API ✗] status: ${error.response?.statusCode} body: ${error.response?.data}');
          }
          if (error.response?.statusCode == 401) {
            onUnauthorized?.call();
          }
          if (error.response?.statusCode == 402) {
            final data = error.response?.data;
            final code = data is Map && data['code'] is String ? data['code'] as String : null;
            final raw = data is Map ? data['message'] : null;
            final message = raw is String && raw.trim().isNotEmpty ? raw.trim() : ApiException.fallbackFor(402);
            onSubscriptionRequired?.call(code, message);
          }
          handler.next(error);
        },
      ),
    );
  }

  ApiClient._hostel(ApiClient base, this._hostelId)
      : _dio = base._dio,
        _tokenProvider = base._tokenProvider;

  /// The same client, asking the server for one hostel's data only: every
  /// request names the hostel, so lists, totals and subscription checks are
  /// about that hostel and never a mix of all the owner's hostels.
  ApiClient forHostel(Future<String?> Function() hostelId) => ApiClient._hostel(this, hostelId);

  /// Lets tests answer requests without a server.
  @visibleForTesting
  set httpClientAdapter(HttpClientAdapter adapter) => _dio.httpClientAdapter = adapter;

  final Dio _dio;
  final Future<String?> Function() _tokenProvider;
  Future<String?> Function()? _hostelId;

  Future<Options?> _withHostel([Options? options]) async {
    final id = await _hostelId?.call();
    if (id == null) return options;
    return (options ?? Options()).copyWith(headers: {...?options?.headers, 'X-Property-Id': id});
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _unwrap(() async => _dio.get(path, queryParameters: queryParameters, options: await _withHostel()));

  /// [data] accepts a plain `Map` (sent as JSON) or form fields depending on
  /// the endpoint — the PG OTP endpoints take form-encoded POST bodies, so
  /// callers pass a plain `Map<String, dynamic>` and Dio form-encodes it
  /// automatically when `contentType` isn't overridden to JSON per-request.
  ///
  /// With an [idempotencyKey] the server carries out the request only once,
  /// also when it is sent again because the answer got lost on the way.
  Future<Map<String, dynamic>> post(String path, {dynamic data, Options? options, String? idempotencyKey}) {
    final o = idempotencyKey == null
        ? options
        : (options ?? Options()).copyWith(headers: {...?options?.headers, 'Idempotency-Key': idempotencyKey});
    return _unwrap(() async => _dio.post(path, data: data, options: await _withHostel(o)));
  }

  Future<Map<String, dynamic>> put(String path, {dynamic data}) =>
      _unwrap(() async => _dio.put(path, data: data, options: await _withHostel()));

  Future<Map<String, dynamic>> patch(String path, {dynamic data}) =>
      _unwrap(() async => _dio.patch(path, data: data, options: await _withHostel()));

  /// Tolerates a `204 No Content` response (empty body) by returning `{}`.
  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final response = await _dio.delete(path, options: await _withHostel());
      final body = response.data;
      if (body == null) return const {};
      if (body is Map<String, dynamic>) return body;
      throw ApiException(message: tr('Unexpected response from server.'));
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> _unwrap(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      final body = response.data;
      if (body is Map<String, dynamic>) return body;
      throw ApiException(message: tr('Unexpected response from server.'));
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException e) {
    final data = e.response?.data;
    final status = e.response?.statusCode;

    if (data is Map<String, dynamic>) {
      final raw = data['message'];
      final message = raw is String && raw.trim().isNotEmpty ? tr(raw.trim()) : ApiException.fallbackFor(status);
      final code = data['code'] is String ? data['code'] as String : null;

      Map<String, List<String>>? fieldErrors;
      final errors = data['errors'];
      if (errors is Map) {
        fieldErrors = errors.map(
          (key, value) => MapEntry(
            key.toString(),
            value is List ? value.map((v) => tr(v.toString())).toList() : [tr(value.toString())],
          ),
        );
      }

      return ApiException(message: message, statusCode: status, code: code, fieldErrors: fieldErrors);
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(message: tr('The server is taking too long to respond. Please check your connection and try again.'));
      case DioExceptionType.connectionError:
        return ApiException(message: tr('Could not reach the server. Check your internet connection and try again.'));
      case DioExceptionType.badCertificate:
        return ApiException(message: tr('A secure connection to the server could not be made. Please try again later.'));
      case DioExceptionType.cancel:
        return ApiException(message: tr('The request was cancelled.'));
      default:
        break;
    }

    return ApiException(message: ApiException.fallbackFor(status), statusCode: status);
  }
}
