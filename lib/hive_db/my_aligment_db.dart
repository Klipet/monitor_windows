import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/material.dart';
part 'my_aligment_db.g.dart';

@HiveType(typeId: 2)
enum MyAlignmentModel {
  @HiveField(0) topRight,
  @HiveField(1) topLeft,
  @HiveField(2) bottomRight,
  @HiveField(3) bottomLeft,
}

class AlignmentAdapter extends TypeAdapter<Alignment> {
  @override
  final int typeId = 0;

  static final _readMap = {
    0: Alignment.topRight,
    1: Alignment.topLeft,
    2: Alignment.bottomRight,
    3: Alignment.bottomLeft,
    4: Alignment.centerRight,  // ✅ добавлено
    5: Alignment.bottomCenter, // ✅ добавлено
    6: Alignment.centerLeft,   // ✅ добавлено
    7: Alignment.topCenter,    // ✅ добавлено
  };

  static final _writeMap = {
    Alignment.topRight: 0,
    Alignment.topLeft: 1,
    Alignment.bottomRight: 2,
    Alignment.bottomLeft: 3,
    Alignment.centerRight: 4,  // ✅ добавлено
    Alignment.bottomCenter: 5, // ✅ добавлено
    Alignment.centerLeft: 6,   // ✅ добавлено
    Alignment.topCenter: 7,    // ✅ добавлено
  };

  @override
  Alignment read(BinaryReader reader) =>
      _readMap[reader.readByte()] ?? Alignment.bottomRight;

  @override
  void write(BinaryWriter writer, Alignment obj) {
    // ✅ Всегда пишем байт — даже если значение неизвестно
    writer.writeByte(_writeMap[obj] ?? 2);
  }
}