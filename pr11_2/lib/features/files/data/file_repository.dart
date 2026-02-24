import 'file_service.dart';

class FileRepository {
  final FileService _service = FileService();

  Future<void> upload(String path,
      {Function(int sent, int total)? onProgress}) async {
    await _service.uploadFile(path, onProgress: onProgress);
  }

  Future<void> download(String filename, String savePath,
      {Function(int received, int total)? onProgress}) async {
    await _service.downloadFile(filename, savePath, onProgress: onProgress);
  }

  Future<List<String>> getFiles() async {
    return await _service.listFiles();
  }
}