import 'package:get/get.dart';
import '../models/measurement_model.dart';
import '../services/firestore_services.dart';

class MeasurementController extends GetxController {
  final FirestoreService _service = FirestoreService();

  Rx<MeasurementModel?> measurement = Rx<MeasurementModel?>(null);
  final String customerId;

  MeasurementController({required this.customerId});

  @override
  void onInit() {
    super.onInit();
    _service.measurementByCustomerStream(customerId).listen((m) {
      measurement.value = m;
    });
  }

  Future<void> saveMeasurement(MeasurementModel measurement) async {
    await _service.addMeasurement(measurement);
    Get.back();
    Get.snackbar(
      'Success',
      'Measurements saved successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> updateMeasurement(MeasurementModel measurement) async {
    await _service.updateMeasurement(measurement);
    Get.back();
    Get.snackbar(
      'Success',
      'Measurements updated successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

