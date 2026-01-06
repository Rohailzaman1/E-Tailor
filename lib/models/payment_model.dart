import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentType {
  advance,
  partial,
  full;

  String get displayName {
    switch (this) {
      case PaymentType.advance:
        return 'Advance';
      case PaymentType.partial:
        return 'Partial';
      case PaymentType.full:
        return 'Full';
    }
  }
}

class PaymentModel {
  final String id;
  final String orderId;
  final String customerId;
  final String customerName;
  final double amount;
  final PaymentType type;
  final String? notes;
  final DateTime paymentDate;
  final DateTime createdAt;

  PaymentModel({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.amount,
    required this.type,
    this.notes,
    required this.paymentDate,
    required this.createdAt,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map, String docId) {
    return PaymentModel(
      id: docId,
      orderId: map['orderId'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      type: PaymentType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => PaymentType.advance,
      ),
      notes: map['notes'],
      paymentDate: map['paymentDate'] != null
          ? (map['paymentDate'] as Timestamp).toDate()
          : DateTime.now(),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerId': customerId,
      'customerName': customerName,
      'amount': amount,
      'type': type.name,
      'notes': notes,
      'paymentDate': Timestamp.fromDate(paymentDate),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
