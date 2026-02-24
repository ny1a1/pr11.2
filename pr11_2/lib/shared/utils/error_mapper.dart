import 'package:dio/dio.dart';

class ErrorMapper {
  static String map(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        return "З’єднання перервано";
      case DioExceptionType.sendTimeout:
        return "Таймаут відправки даних";
      case DioExceptionType.receiveTimeout:
        return "Таймаут отримання даних";
      case DioExceptionType.badResponse:
        return "Помилка відповіді сервера (${err.response?.statusCode})";
      case DioExceptionType.cancel:
        return "Запит було скасовано";
      case DioExceptionType.connectionError:
        return "Помилка з’єднання";
      default:
        return "Невідома помилка мережі";
    }
  }
}