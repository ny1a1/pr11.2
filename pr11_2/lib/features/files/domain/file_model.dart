class FileModel {
  final String name;
  final String path;
  final double progress;
  final bool isUploading;
  final bool isDownloading;

  FileModel({
    required this.name,
    required this.path,
    this.progress = 0.0,
    this.isUploading = false,
    this.isDownloading = false,
  });

  FileModel copyWith({
    String? name,
    String? path,
    double? progress,
    bool? isUploading,
    bool? isDownloading,
  }) {
    return FileModel(
      name: name ?? this.name,
      path: path ?? this.path,
      progress: progress ?? this.progress,
      isUploading: isUploading ?? this.isUploading,
      isDownloading: isDownloading ?? this.isDownloading,
    );
  }
}