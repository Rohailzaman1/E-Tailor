import 'package:get/get.dart';
import '../services/firestore_services.dart';

class DashboardController extends GetxController {
  final FirestoreService _service = FirestoreService();

  RxInt selectedIndex = 0.obs;
  RxMap<String, dynamic> stats = <String, dynamic>{}.obs;
  RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  void changeTab(int index) {
    selectedIndex.value = index;
    if (index == 0) {
      loadStats();
    }
  }

  Future<void> loadStats() async {
    isLoading.value = true;
    try {
      final data = await _service.getDashboardStats();
      stats.value = data;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load statistics');
    } finally {
      isLoading.value = false;
    }
  }

  int get totalCustomers => stats['totalCustomers'] ?? 0;
  int get pendingOrders => stats['pendingOrders'] ?? 0;
  int get overdueOrders => stats['overdueOrders'] ?? 0;
  double get totalRevenue => (stats['totalRevenue'] ?? 0).toDouble();
  double get totalBalance => (stats['totalBalance'] ?? 0).toDouble();
}
