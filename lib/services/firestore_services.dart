import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';
import '../models/order_model.dart';
import '../models/measurement_model.dart';
import '../models/payment_model.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // ============ CUSTOMER OPERATIONS ============
  Stream<List<CustomerModel>> customersStream() {
    return _db
        .collection('customers')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CustomerModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addCustomer(CustomerModel customer) async {
    await _db.collection('customers').add(customer.toMap());
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    await _db
        .collection('customers')
        .doc(customer.id)
        .update(customer.copyWith(updatedAt: DateTime.now()).toMap());
  }

  Future<void> deleteCustomer(String id) async {
    await _db.collection('customers').doc(id).delete();
  }

  Future<CustomerModel?> getCustomer(String id) async {
    final doc = await _db.collection('customers').doc(id).get();
    if (doc.exists) {
      return CustomerModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // ============ ORDER OPERATIONS ============
  Stream<List<OrderModel>> ordersStream() {
    return _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<OrderModel>> ordersByCustomerStream(String customerId) {
    return _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addOrder(OrderModel order) async {
    await _db.collection('orders').add(order.toMap());
  }

  Future<void> updateOrder(OrderModel order) async {
    await _db
        .collection('orders')
        .doc(order.id)
        .update(order.copyWith(updatedAt: DateTime.now()).toMap());
  }

  Future<void> deleteOrder(String id) async {
    await _db.collection('orders').doc(id).delete();
  }

  Future<OrderModel?> getOrder(String id) async {
    final doc = await _db.collection('orders').doc(id).get();
    if (doc.exists) {
      return OrderModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Future<void> updateOrderStatus(String id, OrderStatus status) async {
    await _db.collection('orders').doc(id).update({
      'status': status.name,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // ============ MEASUREMENT OPERATIONS ============
  Stream<List<MeasurementModel>> measurementsStream() {
    return _db
        .collection('measurements')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MeasurementModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<MeasurementModel?> measurementByCustomerStream(String customerId) {
    return _db
        .collection('measurements')
        .where('customerId', isEqualTo: customerId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return MeasurementModel.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
    });
  }

  Future<void> addMeasurement(MeasurementModel measurement) async {
    // Check if measurement exists for this customer
    final existing = await _db
        .collection('measurements')
        .where('customerId', isEqualTo: measurement.customerId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      // Update existing
      await _db
          .collection('measurements')
          .doc(existing.docs.first.id)
          .update(measurement.copyWith(
            id: existing.docs.first.id,
            updatedAt: DateTime.now(),
          ).toMap());
    } else {
      // Add new
      await _db.collection('measurements').add(measurement.toMap());
    }
  }

  Future<void> updateMeasurement(MeasurementModel measurement) async {
    await _db
        .collection('measurements')
        .doc(measurement.id)
        .update(measurement.copyWith(updatedAt: DateTime.now()).toMap());
  }

  Future<void> deleteMeasurement(String id) async {
    await _db.collection('measurements').doc(id).delete();
  }

  // ============ PAYMENT OPERATIONS ============
  Stream<List<PaymentModel>> paymentsStream() {
    return _db
        .collection('payments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<PaymentModel>> paymentsByOrderStream(String orderId) {
    return _db
        .collection('payments')
        .where('orderId', isEqualTo: orderId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<PaymentModel>> paymentsByCustomerStream(String customerId) {
    return _db
        .collection('payments')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addPayment(PaymentModel payment) async {
    await _db.collection('payments').add(payment.toMap());
  }

  Future<void> deletePayment(String id) async {
    await _db.collection('payments').doc(id).delete();
  }

  // ============ STATISTICS ============
  Future<Map<String, dynamic>> getDashboardStats() async {
    final customers = await _db.collection('customers').get();
    final orders = await _db.collection('orders').get();
    final payments = await _db.collection('payments').get();

    final pendingOrders = orders.docs
        .where((doc) => OrderModel.fromMap(doc.data(), doc.id).status != OrderStatus.delivered)
        .length;

    final overdueOrders = orders.docs.where((doc) {
      final order = OrderModel.fromMap(doc.data(), doc.id);
      return order.isOverdue;
    }).length;

    final totalRevenue = payments.docs.fold<double>(
      0,
      (sum, doc) => sum + (doc.data()['amount'] ?? 0).toDouble(),
    );

    final totalOrdersAmount = orders.docs.fold<double>(
      0,
      (sum, doc) => sum + (doc.data()['totalAmount'] ?? 0).toDouble(),
    );

    final totalPaid = totalRevenue;
    final totalBalance = totalOrdersAmount - totalPaid;

    return {
      'totalCustomers': customers.docs.length,
      'pendingOrders': pendingOrders,
      'overdueOrders': overdueOrders,
      'totalRevenue': totalRevenue,
      'totalBalance': totalBalance,
    };
  }
}

// Add extension methods for copyWith
extension OrderModelExtension on OrderModel {
  OrderModel copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? description,
    OrderStatus? status,
    DateTime? orderDate,
    DateTime? deliveryDate,
    double? totalAmount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      description: description ?? this.description,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

extension MeasurementModelExtension on MeasurementModel {
  MeasurementModel copyWith({
    String? id,
    String? customerId,
    double? chest,
    double? waist,
    double? hips,
    double? shoulder,
    double? sleeveLength,
    double? shirtLength,
    double? pantLength,
    double? inseam,
    double? neck,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MeasurementModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      chest: chest ?? this.chest,
      waist: waist ?? this.waist,
      hips: hips ?? this.hips,
      shoulder: shoulder ?? this.shoulder,
      sleeveLength: sleeveLength ?? this.sleeveLength,
      shirtLength: shirtLength ?? this.shirtLength,
      pantLength: pantLength ?? this.pantLength,
      inseam: inseam ?? this.inseam,
      neck: neck ?? this.neck,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
