import 'package:hive/hive.dart';

part 'subject_resource_model.g.dart';

@HiveType(typeId: 0)
class SubjectResource extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String subjectId; // NEW field to link resource to subject

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String path;

  @HiveField(4)
  final DateTime createdAt;

  SubjectResource({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.path,
    required this.createdAt,
  });
}
