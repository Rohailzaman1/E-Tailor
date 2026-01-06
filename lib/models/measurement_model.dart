import 'package:cloud_firestore/cloud_firestore.dart';

class MeasurementModel {
  final String id;
  final String customerId;
  final double chest;
  final double waist;
  final double hips;
  final double shoulder;
  final double sleeveLength;
  final double shirtLength;
  final double pantLength;
  final double inseam;
  final double neck;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  MeasurementModel({
    required this.id,
    required this.customerId,
    required this.chest,
    required this.waist,
    required this.hips,
    required this.shoulder,
    required this.sleeveLength,
    required this.shirtLength,
    required this.pantLength,
    required this.inseam,
    required this.neck,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  factory MeasurementModel.fromMap(Map<String, dynamic> map, String docId) {
    return MeasurementModel(
      id: docId,
      customerId: map['customerId'] ?? '',
      chest: (map['chest'] ?? 0).toDouble(),
      waist: (map['waist'] ?? 0).toDouble(),
      hips: (map['hips'] ?? 0).toDouble(),
      shoulder: (map['shoulder'] ?? 0).toDouble(),
      sleeveLength: (map['sleeveLength'] ?? 0).toDouble(),
      shirtLength: (map['shirtLength'] ?? 0).toDouble(),
      pantLength: (map['pantLength'] ?? 0).toDouble(),
      inseam: (map['inseam'] ?? 0).toDouble(),
      neck: (map['neck'] ?? 0).toDouble(),
      notes: map['notes'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'chest': chest,
      'waist': waist,
      'hips': hips,
      'shoulder': shoulder,
      'sleeveLength': sleeveLength,
      'shirtLength': shirtLength,
      'pantLength': pantLength,
      'inseam': inseam,
      'neck': neck,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }
}
