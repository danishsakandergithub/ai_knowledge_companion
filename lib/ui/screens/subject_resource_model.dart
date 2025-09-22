import 'package:hive/hive.dart';

part 'subject_resource_model.g.dart';

@HiveType(typeId: 0)
class SubjectResource extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String path;

  @HiveField(3)
  DateTime createdAt;

  SubjectResource({
    required this.id,
    required this.name,
    required this.path,
    required this.createdAt,
  });
}
