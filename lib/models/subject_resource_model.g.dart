// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subject_resource_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SubjectResourceAdapter extends TypeAdapter<SubjectResource> {
  @override
  final int typeId = 0;

  @override
  SubjectResource read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubjectResource(
      id: fields[0] as String,
      subjectId: fields[1] as String,
      name: fields[2] as String,
      path: fields[3] as String,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SubjectResource obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.subjectId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.path)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubjectResourceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
