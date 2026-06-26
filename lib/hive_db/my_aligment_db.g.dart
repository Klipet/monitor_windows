// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_aligment_db.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MyAlignmentModelAdapter extends TypeAdapter<MyAlignmentModel> {
  @override
  final int typeId = 2;

  @override
  MyAlignmentModel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return MyAlignmentModel.topRight;
      case 1:
        return MyAlignmentModel.topLeft;
      case 2:
        return MyAlignmentModel.bottomRight;
      case 3:
        return MyAlignmentModel.bottomLeft;
      default:
        return MyAlignmentModel.topRight;
    }
  }

  @override
  void write(BinaryWriter writer, MyAlignmentModel obj) {
    switch (obj) {
      case MyAlignmentModel.topRight:
        writer.writeByte(0);
        break;
      case MyAlignmentModel.topLeft:
        writer.writeByte(1);
        break;
      case MyAlignmentModel.bottomRight:
        writer.writeByte(2);
        break;
      case MyAlignmentModel.bottomLeft:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MyAlignmentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
