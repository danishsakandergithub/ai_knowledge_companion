class Subject {
  final String id;            // Unique ID
  final String title;         // Subject name
  final String? description;  // Optional details

  Subject({
    required this.id,
    required this.title,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
    };
  }

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'],
    );
  }
}
