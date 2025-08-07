import 'dart:developer';
import 'package:dio/dio.dart';
import '../services/local_storage_service.dart';
import '../utils/app_constants.dart';

class DioProvider {
  static Dio create(String? token) {
    final dio = Dio(
      BaseOptions(
        baseUrl: "https://back.thamragroup.com",
        connectTimeout: const Duration(seconds: 51),
        receiveTimeout: const Duration(seconds: 51),
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    if (token != null && token.isNotEmpty) {
      dio.options.headers["Authorization"] = "Bearer $token";
      log('[Dio] Token Set: ${token.substring(0, 10)}...'); // Log first 10 chars
    } else {
      log('[Dio] No token provided');
    }

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final startTime = DateTime.now();
        options.extra['startTime'] = startTime;

        log('''
🔄 REQUEST [${options.method}] → ${options.uri}
Headers: ${options.headers}
Body: ${options.data}
        ''');

        return handler.next(options);
      },
      onResponse: (response, handler) {
        final endTime = DateTime.now();
        final startTime =
            response.requestOptions.extra['startTime'] as DateTime?;
        final duration =
            startTime != null ? endTime.difference(startTime) : null;

        log('''
✅ RESPONSE ← ${response.requestOptions.uri}
Status: ${response.statusCode}
Time: ${duration?.inMilliseconds} ms
Data: ${response.data}
        ''');

        return handler.next(response);
      },
      onError: (DioException e, handler) {
        log('''
❌ ERROR ⛔️
URL: ${e.requestOptions.uri}
Status: ${e.response?.statusCode}
Message: ${e.message}
Response: ${e.response?.data}
        ''');

        return handler.next(e);
      },
    ));

    return dio;
  }
}
