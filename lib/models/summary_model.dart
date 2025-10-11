// lib/models/summary_model.dart
class Summary {
  final String id;
  final String title;
  final String fileUrl;
  final String? filePath;
  final String? textPreview;
  final String subjectId;
  final DateTime createdAt;

  Summary({
    required this.id,
    required this.title,
    required this.fileUrl,
    required this.subjectId,
    required this.createdAt,
    this.filePath,
    this.textPreview,
  });

  factory Summary.fromMap(Map<String, dynamic> map) {
    return Summary(
      id: map['id'].toString(),
      title: map['title'] ?? '',
      fileUrl: map['file_url'] ?? '',
      filePath: map['file_path'],
      textPreview: map['text_preview'],
      subjectId: map['subject_id'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'file_url': fileUrl,
      'file_path': filePath,
      'text_preview': textPreview,
      'subject_id': subjectId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
