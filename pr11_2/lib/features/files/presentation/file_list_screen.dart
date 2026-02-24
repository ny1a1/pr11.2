import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../data/file_repository.dart';
import 'dart:io';

class FileListScreen extends StatefulWidget {
  const FileListScreen({super.key});

  @override
  State<FileListScreen> createState() => _FileListScreenState();
}

class _FileListScreenState extends State<FileListScreen> {
  final FileRepository _repository = FileRepository();
  List<String> _files = [];

  Future<void> _loadFiles() async {
    final files = await _repository.getFiles();
    setState(() {
      _files = files;
    });
  }

  Future<void> _downloadFile(String filename) async {
    if (await Permission.manageExternalStorage.request().isGranted) {
      final dir = Directory("/storage/emulated/0/Download");
      final savePath = "${dir.path}/$filename";
      await Dio().download("http://10.0.2.2:5000/download/$filename", savePath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Downloaded $filename to $savePath")),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Storage permission denied")),
      );
    }
  }

  Future<void> _deleteFile(String filename) async {
    try {
      await Dio().delete("http://10.0.2.2:5000/delete/$filename");
      setState(() {
        _files.remove(filename);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Deleted $filename")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete $filename")),
      );
    }
  }

  Future<void> _renameFile(String oldName, String newName) async {
    try {
      await Dio().post("http://10.0.2.2:5000/rename", data: {
        "oldName": oldName,
        "newName": newName,
      });
      setState(() {
        final index = _files.indexOf(oldName);
        if (index != -1) _files[index] = newName;
      });
      imageCache.clear();
      imageCache.clearLiveImages();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Renamed $oldName to $newName")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to rename $oldName")),
      );
    }
  }

  Future<void> _uploadFile(File file) async {
    try {
      final formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: file.uri.pathSegments.last),
      });
      await Dio().post("http://10.0.2.2:5000/upload", data: formData);

      await _loadFiles();
      imageCache.clear();
      imageCache.clearLiveImages();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File uploaded successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to upload file")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Files")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {},
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: _files.length,
        itemBuilder: (context, index) {
          final file = _files[index];
          final isImage = file.endsWith(".jpg") || file.endsWith(".jpeg") || file.endsWith(".png") || file.endsWith(".webp");

          return ListTile(
            leading: isImage
                ? SizedBox(
              width: 50,
              height: 50,
              child: Image.network(
                "http://10.0.2.2:5000/download/$file?nocache=${DateTime.now().millisecondsSinceEpoch}",
                fit: BoxFit.cover,
                key: ValueKey(file),
              ),
            )
                : const Icon(Icons.insert_drive_file),
            title: Text(file),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _downloadFile(file),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteFile(file),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final extension = file.contains('.') ? file.substring(file.lastIndexOf('.')) : '';
                    final baseName = file.contains('.') ? file.substring(0, file.lastIndexOf('.')) : file;

                    final newBaseName = await showDialog<String>(
                      context: context,
                      builder: (context) {
                        String tempName = baseName;
                        return AlertDialog(
                          title: const Text("Rename file"),
                          content: TextField(
                            onChanged: (value) => tempName = value,
                            decoration: const InputDecoration(hintText: "New name (without extension)"),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, tempName),
                              child: const Text("Rename"),
                            ),
                          ],
                        );
                      },
                    );

                    if (newBaseName != null && newBaseName.isNotEmpty) {
                      final newName = newBaseName + extension;
                      await _renameFile(file, newName);
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}