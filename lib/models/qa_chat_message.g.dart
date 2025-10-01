// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qa_chat_message.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QAChatMessageAdapter extends TypeAdapter<QAChatMessage> {
  @override
  final int typeId = 4;

  @override
  QAChatMessage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QAChatMessage(
      id: fields[0] as String?,
      subjectId: fields[1] as String,
      role: fields[2] as String,
      content: fields[3] as String,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, QAChatMessage obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.subjectId)
      ..writeByte(2)
      ..write(obj.role)
      ..writeByte(3)
      ..write(obj.content)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QAChatMessageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
