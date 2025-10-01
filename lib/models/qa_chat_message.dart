import 'package:hive/hive.dart';

part 'qa_chat_message.g.dart';

@HiveType(typeId: 4) // Ensure this ID is unique in your project
class QAChatMessage extends HiveObject {
  @HiveField(0)
  String? id; // optional, since HiveObject already has a key

  @HiveField(1)
  String subjectId;

  @HiveField(2)
  String role; // "user" | "bot" | "error"

  @HiveField(3)
  String content;

  @HiveField(4)
  DateTime createdAt;

  QAChatMessage({
    this.id,
    required this.subjectId,
    required this.role,
    required this.content,
    required this.createdAt,
  });
}
