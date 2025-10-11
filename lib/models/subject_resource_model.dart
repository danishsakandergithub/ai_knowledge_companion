class SubjectResource {
  final String id;
  final String subjectId;
  final String title;
  final String fileUrl;
  final DateTime uploadedAt;

  SubjectResource({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.fileUrl,
    required this.uploadedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'subject_id': subjectId,
      'title': title,
      'file_url': fileUrl,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }

  factory SubjectResource.fromMap(Map<String, dynamic> map) {
    return SubjectResource(
      id: map['id']?.toString() ?? '',
      subjectId: map['subject_id'] ?? '',
      title: map['title'] ?? '',
      fileUrl: map['file_url'] ?? '',
      uploadedAt: map['uploaded_at'] != null
          ? DateTime.parse(map['uploaded_at'])
          : DateTime.now(),
    );
  }
}
