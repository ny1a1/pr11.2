import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../data/file_repository.dart';
import '../../../shared/widgets/progress_bar.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final FileRepository _repository = FileRepository();
  double _progress = 0.0;
  bool _isUploading = false;

  Future<void> _upload() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _isUploading = true;
        _progress = 0.0;
      });

      final path = result.files.single.path!;
      await _repository.upload(
        path,
        onProgress: (sent, total) {
          setState(() {
            _progress = sent / total;
          });
        },
      );

      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload File")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isUploading)
              ProgressBar(progress: _progress)
            else
              ElevatedButton(
                onPressed: _upload,
                child: const Text("Upload"),
              ),
          ],
        ),
      ),
    );
  }
}