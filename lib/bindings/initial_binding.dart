import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/customer_controller.dart';
import '../controllers/order_controller.dart';
import '../controllers/payment_controller.dart';
import '../theme/theme_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ThemeController());
    Get.put(AuthController());
    Get.put(DashboardController());
    Get.put(CustomerController());
    Get.put(OrderController());
    Get.put(PaymentController());
  }
}