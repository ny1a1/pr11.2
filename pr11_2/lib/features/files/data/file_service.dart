import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';

class FileService {
  final Dio _dio = DioClient().dio;

  Future<void> uploadFile(String path,
      {Function(int sent, int total)? onProgress}) async {
    FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(path),
    });

    await _dio.post(
      '/upload',
      data: formData,
      onSendProgress: onProgress,
    );
  }

  Future<void> downloadFile(String filename, String savePath,
      {Function(int received, int total)? onProgress}) async {
    await _dio.download(
      '/download/$filename',
      savePath,
      onReceiveProgress: onProgress,
    );
  }

  Future<List<String>> listFiles() async {
    final response = await _dio.get('/files');
    final List files = response.data['files'];
    return files.map((f) => f.toString()).toList();
  }
}