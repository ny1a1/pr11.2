import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileStorage {
  Future<String> saveFile(String filename, List<int> bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/$filename");
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<String> getFilePath(String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/$filename";
  }

  Future<void> deleteFile(String filename) async {
    final path = await getFilePath(filename);
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<bool> fileExists(String filename) async {
    final path = await getFilePath(filename);
    return File(path).exists();
  }

  Future<List<String>> listFiles() async {
    final dir = await getApplicationDocumentsDirectory();
    final files = dir.listSync();
    return files.map((f) => f.path.split('/').last).toList();
  }
}