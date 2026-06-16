import '../utils/db_utils.dart';

class BillModel {
  final int? id;
  final int houseId;
  final int periodMonth;
  final int periodYear;
  final double prevMeter;
  final double currMeter;
  final double usageM3;
  final double totalAmount;
  final String status;

  BillModel({
    this.id,
    required this.houseId,
    required this.periodMonth,
    required this.periodYear,
    required this.prevMeter,
    required this.currMeter,
    required this.usageM3,
    required this.totalAmount,
    required this.status,
  });

  factory BillModel.fromMap(Map<String, dynamic> map) {
    return BillModel(
      id: map['id'],
      houseId: map['house_id'],
      periodMonth: map['period_month'],
      periodYear: map['period_year'],
      prevMeter: (map['prev_meter'] ?? 0).toDouble(),
      currMeter: (map['curr_meter'] ?? 0).toDouble(),
      usageM3: (map['usage_m3'] ?? 0).toDouble(),
      totalAmount: (map['total_amount'] ?? 0).toDouble(),
      status: valStrN(map['status']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'house_id': houseId,
      'period_month': periodMonth,
      'period_year': periodYear,
      'prev_meter': prevMeter,
      'curr_meter': currMeter,
      'usage_m3': usageM3,
      'total_amount': totalAmount,
      'status': status,
    };
  }
}
