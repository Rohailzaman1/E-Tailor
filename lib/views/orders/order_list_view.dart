import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../controllers/order_controller.dart';
import '../../models/order_model.dart';
import '../../widgets/animated_search_bar.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_chip.dart';
import 'order_form_dialog.dart';
import '../customers/customer_list_view.dart';

class OrderListView extends StatelessWidget {
  const OrderListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          PopupMenuButton<OrderStatus?>(
            icon: const Icon(Icons.filter_list),
            onSelected: controller.setStatusFilter,
            itemBuilder: (context) => [
              const PopupMenuItem(value: null, child: Text('All Orders')),
              const PopupMenuItem(
                value: OrderStatus.pending,
                child: Text('Pending'),
              ),
              const PopupMenuItem(
                value: OrderStatus.inProgress,
                child: Text('In Progress'),
              ),
              const PopupMenuItem(
                value: OrderStatus.ready,
                child: Text('Ready'),
              ),
              const PopupMenuItem(
                value: OrderStatus.delivered,
                child: Text('Delivered'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AnimatedSearchBar(
              onChanged: (value) => controller.search.value = value,
              hintText: 'Search orders...',
            ),
          ),
          Expanded(
            child: Obx(
              () {
                final orders = controller.filteredOrders;
                if (orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: theme.colorScheme.onSurface.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          controller.search.value.isEmpty
                              ? 'No orders yet'
                              : 'No orders found',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Slidable(
                        endActionPane: ActionPane(
                          motion: const StretchMotion(),
                          children: [
                            SlidableAction(
                              onPressed: (_) => _showDeleteDialog(context, order, controller),
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              icon: Icons.delete,
                              label: 'Delete',
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ],
                        ),
                        child: AppCard(
                          onTap: () => _showOrderDetails(context, order, controller),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          order.customerName,
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          order.description,
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusChip(
                                    label: order.status.displayName,
                                    color: _getStatusColor(order.status),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Due: ${DateFormat('MMM d, y').format(order.deliveryDate)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: order.isOverdue ? Colors.red : null,
                                      fontWeight: order.isOverdue ? FontWeight.bold : null,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '₹${order.totalAmount.toStringAsFixed(0)}',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              if (order.isOverdue) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.warning, size: 16, color: Colors.red),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Overdue',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.dialog(
          const OrderFormDialog(),
          barrierDismissible: false,
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Order'),
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.inProgress:
        return Colors.blue;
      case OrderStatus.ready:
        return Colors.purple;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  void _showOrderDetails(
    BuildContext context,
    OrderModel order,
    OrderController controller,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Order Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            _buildDetailRow('Customer', order.customerName),
            _buildDetailRow('Description', order.description),
            _buildDetailRow('Status', order.status.displayName),
            _buildDetailRow(
              'Order Date',
              DateFormat('MMM d, y').format(order.orderDate),
            ),
            _buildDetailRow(
              'Delivery Date',
              DateFormat('MMM d, y').format(order.deliveryDate),
            ),
            _buildDetailRow('Amount', '₹${order.totalAmount.toStringAsFixed(0)}'),
            const SizedBox(height: 20),
            Text(
              'Update Status',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: OrderStatus.values.map((status) {
                return ChoiceChip(
                  label: Text(status.displayName),
                  selected: order.status == status,
                  onSelected: (selected) {
                    if (selected) {
                      controller.updateOrderStatus(order.id, status);
                      Get.back();
                      Get.snackbar(
                        'Success',
                        'Order status updated',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    OrderModel order,
    OrderController controller,
  ) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Order'),
        content: Text('Are you sure you want to delete this order?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteOrder(order.id);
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
