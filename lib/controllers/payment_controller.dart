import 'package:get/get.dart';
import '../models/payment_model.dart';
import '../models/order_model.dart';
import '../services/firestore_services.dart';

class PaymentController extends GetxController {
  final FirestoreService _service = FirestoreService();

  RxList<PaymentModel> payments = <PaymentModel>[].obs;
  RxList<OrderModel> orders = <OrderModel>[].obs;
  RxString search = ''.obs;
  Rx<String?> selectedOrderId = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    payments.bindStream(_service.paymentsStream());
    orders.bindStream(_service.ordersStream());
  }

  List<PaymentModel> get filteredPayments {
    if (search.value.isEmpty && selectedOrderId.value == null) {
      return payments;
    }

    var filtered = <PaymentModel>[...payments];

    if (selectedOrderId.value != null) {
      filtered = filtered
          .where((p) => p.orderId == selectedOrderId.value)
          .toList();
    }

    if (search.value.isNotEmpty) {
      filtered = filtered
          .where((p) =>
              p.customerName.toLowerCase().contains(search.value.toLowerCase()))
          .toList();
    }

    return filtered;
  }

  double getTotalPaidForOrder(String orderId) {
    return payments
        .where((p) => p.orderId == orderId)
        .fold(0.0, (sum, p) => sum + p.amount);
  }

  double getBalanceForOrder(String orderId) {
    final order = orders.firstWhereOrNull((o) => o.id == orderId);
    if (order == null) return 0.0;
    final paid = getTotalPaidForOrder(orderId);
    return order.totalAmount - paid;
  }

  double get totalRevenue =>
      payments.fold(0.0, (sum, p) => sum + p.amount);

  double get totalBalance {
    final totalOrdersAmount =
        orders.fold(0.0, (sum, o) => sum + o.totalAmount);
    return totalOrdersAmount - totalRevenue;
  }

  void addPayment(PaymentModel payment) => _service.addPayment(payment);

  void deletePayment(String id) => _service.deletePayment(id);

  void setOrderFilter(String? orderId) {
    selectedOrderId.value = orderId;
  }

  void clearFilters() {
    search.value = '';
    selectedOrderId.value = null;
  }
}

