import 'package:get/get.dart';
import '../models/customer_model.dart';
import '../services/firestore_services.dart';

class CustomerController extends GetxController {
  final FirestoreService _service = FirestoreService();

  RxList<CustomerModel> customers = <CustomerModel>[].obs;
  RxString search = ''.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    customers.bindStream(_service.customersStream());
  }

  List<CustomerModel> get filteredCustomers {
    if (search.value.isEmpty) return customers;
    return customers
        .where((c) =>
            c.name.toLowerCase().contains(search.value.toLowerCase()) ||
            c.phone.contains(search.value) ||
            (c.email?.toLowerCase().contains(search.value.toLowerCase()) ?? false))
        .toList();
  }

  void addCustomer(CustomerModel c) {
    isLoading.value = true;
    _service.addCustomer(c).then((_) {
      isLoading.value = false;
      Get.back();
      Get.snackbar(
        'Success',
        'Customer added successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    }).catchError((e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to add customer');
    });
  }

  void editCustomer(CustomerModel c) {
    isLoading.value = true;
    _service.updateCustomer(c).then((_) {
      isLoading.value = false;
      Get.back();
      Get.snackbar(
        'Success',
        'Customer updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    }).catchError((e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to update customer');
    });
  }

  void deleteCustomer(String id) {
    _service.deleteCustomer(id);
    Get.snackbar(
      'Success',
      'Customer deleted successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
