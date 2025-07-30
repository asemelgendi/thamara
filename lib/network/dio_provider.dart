import 'package:dio/dio.dart';

import '../utils/app_constants.dart';

class DioProvider {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 3),
        receiveTimeout: const Duration(seconds: 3),
        responseType: ResponseType.json,
      ),
    );
    dio.interceptors.add(LogInterceptor(responseBody: true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.next(options);
        },
        onError: (e, handler) {
          handler.next(e);
        },
      ),
    );
    return dio;
  }
}
