// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood_type.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MoodTypeAdapter extends TypeAdapter<MoodType> {
  @override
  final int typeId = 2;

  @override
  MoodType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return MoodType.good;
      case 1:
        return MoodType.okay;
      case 2:
        return MoodType.heavy;
      default:
        return MoodType.good;
    }
  }

  @override
  void write(BinaryWriter writer, MoodType obj) {
    switch (obj) {
      case MoodType.good:
        writer.writeByte(0);
        break;
      case MoodType.okay:
        writer.writeByte(1);
        break;
      case MoodType.heavy:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoodTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
