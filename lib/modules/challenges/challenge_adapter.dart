import 'package:hive/hive.dart';
import 'challenge_model.dart';

class ChallengeAdapter extends TypeAdapter<ChallengeModel> {
  @override
  final int typeId = 0;

  @override
  ChallengeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChallengeModel(
      id: fields[0] as int?,
      title: fields[1] as String,
      description: fields[2] as String,
      isCompleted: fields[3] as bool,
      rewardPoints: fields[4] as int,
      type: fields[5] as String,
      category: fields[6] as String?,
      targetLevel: fields[7] as int?,
      targetScore: fields[8] as int?,
      timeLimit: fields[9] as int?,
      expiryDate: fields[10] as String?,
      createdAt: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ChallengeModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.rewardPoints)
      ..writeByte(5)
      ..write(obj.type)
      ..writeByte(6)
      ..write(obj.category)
      ..writeByte(7)
      ..write(obj.targetLevel)
      ..writeByte(8)
      ..write(obj.targetScore)
      ..writeByte(9)
      ..write(obj.timeLimit)
      ..writeByte(10)
      ..write(obj.expiryDate)
      ..writeByte(11)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChallengeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
