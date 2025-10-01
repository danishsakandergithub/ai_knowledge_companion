import 'package:hive/hive.dart';

part 'summary_model.g.dart';

@HiveType(typeId: 1)
class Summary extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String subjectId;

  @HiveField(2)
  final String title; // keep required

  @HiveField(3)
  final String summaryText; // keep required

  @HiveField(4)
  final DateTime createdAt;

  Summary({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.summaryText,
    required this.createdAt,
  });
}
