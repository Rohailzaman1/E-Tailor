import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../controllers/customer_controller.dart';
import '../../widgets/animated_search_bar.dart';
import '../../widgets/app_card.dart';
import '../../widgets/animated_list_item.dart';
import '../../widgets/animated_dialog.dart';
import '../../models/customer_model.dart';
import 'customer_form_dialog.dart';
import 'measurement_view.dart';
import '../orders/order_form_dialog.dart';

class CustomerListView extends StatelessWidget {
  const CustomerListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CustomerController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          Obx(
            () => controller.customers.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () {},
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AnimatedSearchBar(
              onChanged: (value) => controller.search.value = value,
              hintText: 'Search customers...',
            ),
          ),
          Expanded(
            child: Obx(
              () {
                final customers = controller.filteredCustomers;
                if (controller.isLoading.value && customers.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (customers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: theme.colorScheme.onSurface.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          controller.search.value.isEmpty
                              ? 'No customers yet'
                              : 'No customers found',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        if (controller.search.value.isEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Tap the + button to add a customer',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: customers.length,
                  itemBuilder: (context, index) {
                    final customer = customers[index];
                    return AnimatedListItem(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Slidable(
                          endActionPane: ActionPane(
                            motion: const StretchMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (_) => _showDeleteDialog(context, customer, controller),
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                icon: Icons.delete,
                                label: 'Delete',
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ],
                          ),
                          child: AppCard(
                            index: index,
                            onTap: () => _showCustomerOptions(context, customer),
                            child: Row(
                            children: [
                              Hero(
                                tag: 'customer_${customer.id}',
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                  child: Text(
                                    customer.name.isNotEmpty
                                        ? customer.name[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customer.name,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.phone,
                                          size: 14,
                                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          customer.phone,
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (customer.email != null && customer.email!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.email,
                                            size: 14,
                                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              customer.email!,
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                color: theme.colorScheme.onSurface.withOpacity(0.6),
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: theme.colorScheme.onSurface.withOpacity(0.3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.elasticOut,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: FloatingActionButton.extended(
              onPressed: () => AnimatedDialog.show(
                context: context,
                child: const CustomerFormDialog(),
                barrierDismissible: false,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Customer'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCustomerOptions(BuildContext context, CustomerModel customer) {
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
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Customer'),
              onTap: () {
                Get.back();
                Get.dialog(
                  CustomerFormDialog(customer: customer),
                  barrierDismissible: false,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.straighten),
              title: const Text('Measurements'),
              onTap: () {
                Get.back();
                Get.to(
                  () => MeasurementView(customerId: customer.id),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_shopping_cart),
              title: const Text('New Order'),
              onTap: () {
                Get.back();
                Get.dialog(
                  OrderFormDialog(customerId: customer.id, customerName: customer.name),
                  barrierDismissible: false,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Call'),
              onTap: () {
                Get.back();
                // Implement phone call
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    CustomerModel customer,
    CustomerController controller,
  ) {
    AnimatedDialog.show(
      context: context,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text('Delete Customer'),
        content: Text('Are you sure you want to delete ${customer.name}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteCustomer(customer.id);
              Get.back();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
