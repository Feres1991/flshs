class ConveyanceFeeModel {
  final String month;
  final String monthLabel;
  final int fee;
  final String dueDate;
  final bool finable;
  final int fineType;
  final int fineAmount;
  final double fineCalculated;
  final int distance;
  final String pickupTime;

  ConveyanceFeeModel({
    required this.month,
    required this.monthLabel,
    required this.fee,
    required this.dueDate,
    required this.finable,
    required this.fineType,
    required this.fineAmount,
    required this.fineCalculated,
    required this.distance,
    required this.pickupTime,
  });

  factory ConveyanceFeeModel.fromJson(Map<String, dynamic> json) {
    return ConveyanceFeeModel(
      month: json['month'] ?? '',
      monthLabel: json['month_label'] ?? '',
      fee: json['fee'] ?? 0,
      dueDate: json['due_date'] ?? '',
      finable: json['finable'] ?? false,
      fineType: json['fine_type'] ?? 0,
      fineAmount: json['fine_amount'] ?? 0,
      fineCalculated: (json['fine_calculated'] as num?)?.toDouble() ?? 0.0,
      distance: json['distance'] ?? 0,
      pickupTime: json['pickup_time'] ?? '',
    );
  }
}
