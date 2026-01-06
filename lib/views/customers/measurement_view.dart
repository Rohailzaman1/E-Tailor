import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/measurement_controller.dart';
import '../../models/measurement_model.dart';
import '../../widgets/primary_button.dart';

class MeasurementView extends StatefulWidget {
  final String customerId;

  const MeasurementView({super.key, required this.customerId});

  @override
  State<MeasurementView> createState() => _MeasurementViewState();
}

class _MeasurementViewState extends State<MeasurementView> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  late MeasurementController _controller;

  double _chest = 36;
  double _waist = 30;
  double _hips = 36;
  double _shoulder = 16;
  double _sleeveLength = 24;
  double _shirtLength = 30;
  double _pantLength = 40;
  double _inseam = 32;
  double _neck = 15;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(MeasurementController(customerId: widget.customerId));
    _loadExistingMeasurements();
  }

  void _loadExistingMeasurements() {
    _controller.measurement.listen((measurement) {
      if (measurement != null) {
        setState(() {
          _chest = measurement.chest;
          _waist = measurement.waist;
          _hips = measurement.hips;
          _shoulder = measurement.shoulder;
          _sleeveLength = measurement.sleeveLength;
          _shirtLength = measurement.shirtLength;
          _pantLength = measurement.pantLength;
          _inseam = measurement.inseam;
          _neck = measurement.neck;
          _notesController.text = measurement.notes ?? '';
        });
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Widget _buildMeasurementSlider({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
    required double min,
    required double max,
    String unit = 'inches',
  }) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${value.toStringAsFixed(1)} $unit',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) * 10).toInt(),
            onChanged: onChanged,
            activeColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }

  void _saveMeasurements() {
    final measurement = MeasurementModel(
      id: _controller.measurement.value?.id ?? '',
      customerId: widget.customerId,
      chest: _chest,
      waist: _waist,
      hips: _hips,
      shoulder: _shoulder,
      sleeveLength: _sleeveLength,
      shirtLength: _shirtLength,
      pantLength: _pantLength,
      inseam: _inseam,
      neck: _neck,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: _controller.measurement.value?.createdAt ?? DateTime.now(),
    );

    if (_controller.measurement.value == null) {
      _controller.saveMeasurement(measurement);
    } else {
      _controller.updateMeasurement(measurement);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Measurements'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.straighten,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Body Measurements',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Adjust sliders to set measurements',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Upper Body Measurements
              Text(
                'Upper Body',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildMeasurementSlider(
                label: 'Chest',
                value: _chest,
                onChanged: (v) => setState(() => _chest = v),
                min: 28,
                max: 60,
              ),
              _buildMeasurementSlider(
                label: 'Waist',
                value: _waist,
                onChanged: (v) => setState(() => _waist = v),
                min: 24,
                max: 50,
              ),
              _buildMeasurementSlider(
                label: 'Hips',
                value: _hips,
                onChanged: (v) => setState(() => _hips = v),
                min: 28,
                max: 60,
              ),
              _buildMeasurementSlider(
                label: 'Shoulder',
                value: _shoulder,
                onChanged: (v) => setState(() => _shoulder = v),
                min: 12,
                max: 24,
              ),
              _buildMeasurementSlider(
                label: 'Neck',
                value: _neck,
                onChanged: (v) => setState(() => _neck = v),
                min: 12,
                max: 20,
              ),

              const SizedBox(height: 24),

              // Shirt Measurements
              Text(
                'Shirt',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildMeasurementSlider(
                label: 'Sleeve Length',
                value: _sleeveLength,
                onChanged: (v) => setState(() => _sleeveLength = v),
                min: 18,
                max: 36,
              ),
              _buildMeasurementSlider(
                label: 'Shirt Length',
                value: _shirtLength,
                onChanged: (v) => setState(() => _shirtLength = v),
                min: 24,
                max: 40,
              ),

              const SizedBox(height: 24),

              // Pant Measurements
              Text(
                'Pant',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildMeasurementSlider(
                label: 'Pant Length',
                value: _pantLength,
                onChanged: (v) => setState(() => _pantLength = v),
                min: 32,
                max: 48,
              ),
              _buildMeasurementSlider(
                label: 'Inseam',
                value: _inseam,
                onChanged: (v) => setState(() => _inseam = v),
                min: 24,
                max: 40,
              ),

              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Save Button
              PrimaryButton(
                title: 'Save Measurements',
                onTap: _saveMeasurements,
                icon: Icons.save,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
