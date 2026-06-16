import '../utils/db_utils.dart';

class HouseModel {
  final int? id;
  final int userId;
  final String houseNumber;
  final double lastMeter;

  HouseModel({
    this.id,
    required this.userId,
    required this.houseNumber,
    required this.lastMeter,
  });

  factory HouseModel.fromMap(Map<String, dynamic> map) {
    return HouseModel(
      id: map['id'],
      userId: map['user_id'],
      houseNumber: valStrN(map['house_number']),
      lastMeter: (map['last_meter'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'house_number': houseNumber,
      'last_meter': lastMeter,
    };
  }
}
