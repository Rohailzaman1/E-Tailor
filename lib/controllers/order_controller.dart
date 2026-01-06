import 'package:get/get.dart';
import '../models/order_model.dart';
import '../services/firestore_services.dart';

class OrderController extends GetxController {
  final FirestoreService _service = FirestoreService();

  RxList<OrderModel> orders = <OrderModel>[].obs;
  RxString search = ''.obs;
  Rx<OrderStatus?> statusFilter = Rx<OrderStatus?>(null);

  @override
  void onInit() {
    super.onInit();
    orders.bindStream(_service.ordersStream());
  }

  List<OrderModel> get filteredOrders {
    var filtered = orders;

    if (statusFilter.value != null) {
      filtered = filtered.where((o) => o.status == statusFilter.value).toList().obs;
    }

    if (search.value.isNotEmpty) {
      filtered = filtered
          .where((o) =>
              o.customerName.toLowerCase().contains(search.value.toLowerCase()) ||
              o.description.toLowerCase().contains(search.value.toLowerCase()))
          .toList()
          .obs;
    }

    return filtered;
  }

  List<OrderModel> get pendingOrders =>
      orders.where((o) => o.status != OrderStatus.delivered).toList();

  List<OrderModel> get overdueOrders => orders.where((o) => o.isOverdue).toList();

  void addOrder(OrderModel order) => _service.addOrder(order);

  void updateOrder(OrderModel order) => _service.updateOrder(order);

  void deleteOrder(String id) => _service.deleteOrder(id);

  void updateOrderStatus(String id, OrderStatus status) =>
      _service.updateOrderStatus(id, status);

  void setStatusFilter(OrderStatus? status) {
    statusFilter.value = status;
  }

  void clearFilters() {
    search.value = '';
    statusFilter.value = null;
  }
}

