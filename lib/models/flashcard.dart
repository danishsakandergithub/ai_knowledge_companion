class Note {
  final String id;          // Unique ID
  final String subjectId;   // Belongs to which subject
  final String content;     // The text or summary
  final DateTime createdAt; // Timestamp
  final String? type;       // e.g. "text", "pdf", "audio"

  Note({
    required this.id,
    required this.subjectId,
    required this.content,
    required this.createdAt,
    this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectId': subjectId,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'type': type,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] ?? '',
      subjectId: map['subjectId'] ?? '',
      content: map['content'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      type: map['type'],
    );
  }
}
