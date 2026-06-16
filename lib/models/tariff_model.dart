class TariffModel {
  final int? id;
  final double minM3;
  final double? maxM3;
  final double pricePerM3;

  TariffModel({
    this.id,
    required this.minM3,
    this.maxM3,
    required this.pricePerM3,
  });

  factory TariffModel.fromMap(Map<String, dynamic> map) {
    return TariffModel(
      id: map['id'],
      minM3: (map['min_m3'] ?? 0).toDouble(),
      maxM3: map['max_m3'] != null ? (map['max_m3'] as num).toDouble() : null,
      pricePerM3: (map['price_per_m3'] ?? 0).toDouble(),
    );
  }

  String get label {
    if (maxM3 == null) return '> ${minM3.toStringAsFixed(0)} m\u00B3';
    return '${minM3.toStringAsFixed(0)} - ${maxM3!.toStringAsFixed(0)} m\u00B3';
  }
}
