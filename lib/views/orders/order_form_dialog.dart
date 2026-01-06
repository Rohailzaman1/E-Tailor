import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/customer_controller.dart';
import '../../models/order_model.dart';
import '../../widgets/primary_button.dart';
import '../customers/customer_list_view.dart';

class OrderFormDialog extends StatefulWidget {
  final String? customerId;
  final String? customerName;
  final OrderModel? order;

  const OrderFormDialog({
    super.key,
    this.customerId,
    this.customerName,
    this.order,
  });

  @override
  State<OrderFormDialog> createState() => _OrderFormDialogState();
}

class _OrderFormDialogState extends State<OrderFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  String? _selectedCustomerId;
  String? _selectedCustomerName;
  DateTime _orderDate = DateTime.now();
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7));
  OrderStatus _status = OrderStatus.pending;

  @override
  void initState() {
    super.initState();
    _selectedCustomerId = widget.customerId;
    _selectedCustomerName = widget.customerName;
    if (widget.order != null) {
      _descriptionController.text = widget.order!.description;
      _amountController.text = widget.order!.totalAmount.toStringAsFixed(0);
      _selectedCustomerId = widget.order!.customerId;
      _selectedCustomerName = widget.order!.customerName;
      _orderDate = widget.order!.orderDate;
      _deliveryDate = widget.order!.deliveryDate;
      _status = widget.order!.status;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isDelivery) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isDelivery ? _deliveryDate : _orderDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isDelivery) {
          _deliveryDate = picked;
        } else {
          _orderDate = picked;
        }
      });
    }
  }

  void _selectCustomer() {
    final customerController = Get.find<CustomerController>();
    if (customerController.customers.isEmpty) {
      Get.snackbar(
        'No Customers',
        'Please add a customer first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Customer',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: customerController.customers.length,
                itemBuilder: (context, index) {
                  final customer = customerController.customers[index];
                  return ListTile(
                    title: Text(customer.name),
                    subtitle: Text(customer.phone),
                    onTap: () {
                      setState(() {
                        _selectedCustomerId = customer.id;
                        _selectedCustomerName = customer.name;
                      });
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveOrder() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomerId == null) {
      Get.snackbar('Error', 'Please select a customer');
      return;
    }

    final controller = Get.find<OrderController>();
    final order = OrderModel(
      id: widget.order?.id ?? '',
      customerId: _selectedCustomerId!,
      customerName: _selectedCustomerName!,
      description: _descriptionController.text.trim(),
      status: _status,
      orderDate: _orderDate,
      deliveryDate: _deliveryDate,
      totalAmount: double.tryParse(_amountController.text) ?? 0,
      createdAt: widget.order?.createdAt ?? DateTime.now(),
    );

    if (widget.order == null) {
      controller.addOrder(order);
    } else {
      controller.updateOrder(order);
    }
    Get.back();
    Get.snackbar(
      'Success',
      widget.order == null ? 'Order added successfully' : 'Order updated successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.order != null;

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
                        isEdit ? 'Edit Order' : 'New Order',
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

                  // Customer Selection
                  InkWell(
                    onTap: _selectCustomer,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.person, color: theme.colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Customer',
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  _selectedCustomerName ?? 'Select Customer',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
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

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description *',
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Total Amount (₹) *',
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

                  // Order Date
                  InkWell(
                    onTap: () => _selectDate(context, false),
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
                                  'Order Date',
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  DateFormat('MMM d, y').format(_orderDate),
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

                  // Delivery Date
                  InkWell(
                    onTap: () => _selectDate(context, true),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.event, color: theme.colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Delivery Date',
                                  style: theme.textTheme.labelSmall,
                                ),
                                Text(
                                  DateFormat('MMM d, y').format(_deliveryDate),
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  PrimaryButton(
                    title: isEdit ? 'Update Order' : 'Create Order',
                    onTap: _saveOrder,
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

