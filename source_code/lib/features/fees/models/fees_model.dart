import 'package:my_school/features/fees/models/fees_status.dart';

class FeesModel {
  final int id;
  final String feesGroup;
  final String feesType;
  final double amount;
  final double fineAmount;
  final DateTime dueDate;
  final DateTime date;
  final List<Payment> payments;

  FeesModel({
    required this.id,
    required this.feesGroup,
    required this.feesType,
    required this.amount,
    required this.fineAmount,
    required this.dueDate,
    required this.date,
    required this.payments,
  });

  factory FeesModel.fromJson(Map<String, dynamic> json) {
    return FeesModel(
      id: json['id'],
      feesGroup: json['fees_group'],
      feesType: json['fees_type'],
      amount: (json['amount'] as num).toDouble(),
      fineAmount: (json['fine_amount'] as num).toDouble(),
      dueDate: DateTime.parse(json['due_date']).toLocal(),
      date: DateTime.parse(json['date']).toLocal(),
      payments: (json['payments'] as List).map((e) => Payment.fromJson(e)).toList(),
    );
  }

  double get totalAmount => amount + fineAmount;
  double get paidAmount => payments.fold(0, (sum, item) => sum + item.amount);
  double get dueAmount => totalAmount - paidAmount;

  /// ✅ Computed payment status (not from backend)
  FeesStatus get status {
    return switch (true) {
      _ when totalAmount == paidAmount => FeesStatus.paid,
      _ when paidAmount == 0.0 => FeesStatus.unpaid,
      _ when totalAmount > paidAmount => FeesStatus.partial,
      _ when totalAmount < paidAmount => FeesStatus.overPaid,
      _ => FeesStatus.unknown,
    };
  }
}

class Payment {
  final int id;
  final DateTime date;
  final double amount;
  final String paymentMethod;
  final String? attachment;
  final String? note;

  Payment({
    required this.id,
    required this.date,
    required this.amount,
    required this.paymentMethod,
    this.attachment,
    this.note,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      date: DateTime.parse(json['date']).toLocal(),
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['payment_method'],
      attachment: json['attachment'],
      note: json['note'],
    );
  }
}
