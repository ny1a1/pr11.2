import 'package:dio/dio.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String message = _mapError(err);
    print("Error: $message");
    super.onError(err, handler);
  }

  String _mapError(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        return "З’єднання перервано";
      case DioExceptionType.receiveTimeout:
        return "Таймаут отримання даних";
      case DioExceptionType.badResponse:
        return "Помилка відповіді сервера";
      default:
        return "Помилка мережі";
    }
  }
}