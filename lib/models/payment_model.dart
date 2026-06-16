import '../utils/db_utils.dart';

class PaymentModel {
  final int? id;
  final int billId;
  final int houseId;
  final String paymentMethod;
  final String status;
  final String? photoPath;
  final int? verifiedBy;
  final String? createdAt;
  final String? houseNumber;
  final String? ownerName;
  final String? noWa;
  final String? address;
  final double? prevMeter;
  final double? currMeter;
  final double? usageM3;
  final double? totalAmount;
  final int? periodMonth;
  final int? periodYear;

  PaymentModel({
    this.id,
    required this.billId,
    required this.houseId,
    required this.paymentMethod,
    required this.status,
    this.photoPath,
    this.verifiedBy,
    this.createdAt,
    this.houseNumber,
    this.ownerName,
    this.noWa,
    this.address,
    this.prevMeter,
    this.currMeter,
    this.usageM3,
    this.totalAmount,
    this.periodMonth,
    this.periodYear,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'],
      billId: map['bill_id'],
      houseId: map['house_id'],
      paymentMethod: valStrN(map['payment_method']),
      status: valStrN(map['status']),
      photoPath: valStr(map['photo_path']),
      verifiedBy: map['verified_by'],
      createdAt: valStr(map['created_at']),
      houseNumber: valStr(map['house_number']),
      ownerName: valStr(map['owner_name']),
      noWa: valStr(map['no_wa']),
      address: valStr(map['address']),
      prevMeter: map['prev_meter'] != null ? (map['prev_meter'] as num).toDouble() : null,
      currMeter: map['curr_meter'] != null ? (map['curr_meter'] as num).toDouble() : null,
      usageM3: map['usage_m3'] != null ? (map['usage_m3'] as num).toDouble() : null,
      totalAmount: map['total_amount'] != null ? (map['total_amount'] as num).toDouble() : null,
      periodMonth: map['period_month'],
      periodYear: map['period_year'],
    );
  }

  String get methodLabel => paymentMethod == 'qris' ? 'QRIS' : 'Tunai';

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Menunggu';
      case 'verified': return 'Terverifikasi';
      case 'rejected': return 'Ditolak';
      default: return status;
    }
  }
}
