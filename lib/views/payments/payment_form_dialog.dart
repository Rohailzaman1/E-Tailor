import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/payment_controller.dart';
import '../../controllers/order_controller.dart';
import '../../models/payment_model.dart';
import '../../widgets/primary_button.dart';

class PaymentFormDialog extends StatefulWidget {
  const PaymentFormDialog({super.key});

  @override
  State<PaymentFormDialog> createState() => _PaymentFormDialogState();
}

class _PaymentFormDialogState extends State<PaymentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedOrderId;
  PaymentType _type = PaymentType.advance;
  DateTime _paymentDate = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _paymentDate = picked;
      });
    }
  }

  void _selectOrder() {
    final orderController = Get.find<OrderController>();
    if (orderController.orders.isEmpty) {
      Get.snackbar(
        'No Orders',
        'Please create an order first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final orderController = Get.find<OrderController>();
        final paymentController = Get.find<PaymentController>();

        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Order',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: orderController.orders.length,
                  itemBuilder: (context, index) {
                    final order = orderController.orders[index];
                    final paid = paymentController.getTotalPaidForOrder(order.id);
                    final balance = order.totalAmount - paid;

                    return ListTile(
                      title: Text(order.customerName),
                      subtitle: Text(
                        '₹${order.totalAmount.toStringAsFixed(0)} | Balance: ₹${balance.toStringAsFixed(0)}',
                      ),
                      trailing: balance <= 0
                          ? const Chip(
                              label: Text('Paid'),
                              backgroundColor: Colors.green,
                            )
                          : null,
                      onTap: balance <= 0
                          ? null
                          : () {
                              setState(() {
                                _selectedOrderId = order.id;
                              });
                              Get.back();
                            },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _savePayment() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedOrderId == null) {
      Get.snackbar('Error', 'Please select an order');
      return;
    }

    final paymentController = Get.find<PaymentController>();
    final orderController = Get.find<OrderController>();

    final order = orderController.orders.firstWhere(
      (o) => o.id == _selectedOrderId,
    );

    final payment = PaymentModel(
      id: '',
      orderId: _selectedOrderId!,
      customerId: order.customerId,
      customerName: order.customerName,
      amount: double.tryParse(_amountController.text) ?? 0,
      type: _type,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      paymentDate: _paymentDate,
      createdAt: DateTime.now(),
    );

    paymentController.addPayment(payment);
    Get.back();
    Get.snackbar(
      'Success',
      'Payment added successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paymentController = Get.find<PaymentController>();
    final orderController = Get.find<OrderController>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add Payment',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Order Selection
                  InkWell(
                    onTap: _selectOrder,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.shopping_bag, color: theme.colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order',
                                  style: theme.textTheme.labelSmall,
                                ),
                                Builder(
                                  builder: (context) {
                                    if (_selectedOrderId == null) {
                                      return Text(
                                        'Select Order',
                                        style: theme.textTheme.bodyLarge,
                                      );
                                    }
                                    return Obx(() {
                                      final order = orderController.orders.firstWhereOrNull(
                                        (o) => o.id == _selectedOrderId,
                                      );
                                      if (order == null) {
                                        return Text(
                                          'Select Order',
                                          style: theme.textTheme.bodyLarge,
                                        );
                                      }
                                      final paid = paymentController.getTotalPaidForOrder(order.id);
                                      final balance = order.totalAmount - paid;
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            order.customerName,
                                            style: theme.textTheme.bodyLarge?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'Balance: ₹${balance.toStringAsFixed(0)}',
                                            style: theme.textTheme.bodySmall?.copyWith(
                                              color: balance > 0 ? Colors.orange : Colors.green,
                                            ),
                                          ),
                                        ],
                                      );
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Payment Type
                  Text(
                    'Payment Type',
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: PaymentType.values.map((type) {
                      return ChoiceChip(
                        label: Text(type.displayName),
                        selected: _type == type,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _type = type;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Amount (₹) *',
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter an amount';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Payment Date
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, color: theme.colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Payment Date',
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  DateFormat('MMM d, y').format(_paymentDate),
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      prefixIcon: Icon(Icons.note),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  PrimaryButton(
                    title: 'Add Payment',
                    onTap: _savePayment,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

