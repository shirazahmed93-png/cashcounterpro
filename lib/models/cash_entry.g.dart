// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CashEntryAdapter extends TypeAdapter<CashEntry> {
  @override
  final int typeId = 0;

  @override
  CashEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CashEntry(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      denominations: (fields[2] as Map).cast<int, int>(),
      totalAmount: fields[3] as double,
      totalNotes: fields[4] as int,
      totalCoins: fields[5] as int,
      title: fields[6] as String?,
      description: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CashEntry obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.denominations)
      ..writeByte(3)
      ..write(obj.totalAmount)
      ..writeByte(4)
      ..write(obj.totalNotes)
      ..writeByte(5)
      ..write(obj.totalCoins)
      ..writeByte(6)
      ..write(obj.title)
      ..writeByte(7)
      ..write(obj.description);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CashEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
