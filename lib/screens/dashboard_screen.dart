import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_controller.dart';
import '../utils/constants.dart';
import '../widgets/order_card.dart';
import 'add_order_screen.dart';
import 'search_filter_screen.dart';

class DashboardScreen extends StatelessWidget {
  final OrderController orderController = Get.put(OrderController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          AppStrings.dashboard,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: AppColors.primary),
            onPressed: () {
              Get.to(() => SearchFilterScreen());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsCards(),
          _buildSearchBar(),
          _buildStatusFilter(),
          Expanded(
            child: _buildOrdersList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.to(() => AddOrderScreen());
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: Icon(Icons.add),
        label: Text('Add Order'),
      ),
    );
  }

  Widget _buildStatsCards() {
    return Container(
      height: 120,
      padding: EdgeInsets.all(16),
      child: Obx(() => Row(
        children: [
          _buildStatCard(
            'Total',
            orderController.totalOrders.toString(),
            AppColors.primary,
            Icons.receipt_long,
          ),
          SizedBox(width: 12),
          _buildStatCard(
            'Pending',
            orderController.pendingOrders.toString(),
            AppColors.warning,
            Icons.pending_actions,
          ),
          SizedBox(width: 12),
          _buildStatCard(
            'In Progress',
            orderController.inProgressOrders.toString(),
            AppColors.info,
            Icons.work_outline,
          ),
          SizedBox(width: 12),
          _buildStatCard(
            'Completed',
            orderController.completedOrders.toString(),
            AppColors.success,
            Icons.check_circle_outline,
          ),
        ],
      )),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        onChanged: (value) => orderController.searchOrders(value),
        decoration: InputDecoration(
          hintText: 'Search orders...',
          prefixIcon: Icon(Icons.search, color: AppColors.secondary),
          suffixIcon: Obx(() => orderController.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: AppColors.secondary),
                  onPressed: () => orderController.searchOrders(''),
                )
              : SizedBox()),
        ),
      ),
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      height: 50,
      margin: EdgeInsets.symmetric(vertical: 16),
      child: Obx(() => ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFilterChip('All'),
          ...OrderStatus.getAllStatuses().map((status) => _buildFilterChip(status)),
        ],
      )),
    );
  }

  Widget _buildFilterChip(String status) {
    return Obx(() => Container(
      margin: EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(status),
        selected: orderController.selectedStatus.value == status,
        onSelected: (selected) {
          if (selected) {
            orderController.filterByStatus(status);
          }
        },
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary.withOpacity(0.2),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: orderController.selectedStatus.value == status
              ? AppColors.primary
              : AppColors.secondary,
          fontWeight: orderController.selectedStatus.value == status
              ? FontWeight.w600
              : FontWeight.normal,
        ),
        side: BorderSide(
          color: orderController.selectedStatus.value == status
              ? AppColors.primary
              : Colors.grey.shade300,
        ),
      ),
    ));
  }

  Widget _buildOrdersList() {
    return Obx(() {
      if (orderController.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      }

      if (orderController.filteredOrders.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 64,
                color: AppColors.secondary,
              ),
              SizedBox(height: 16),
              Text(
                'No orders found',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Try adjusting your search or filters',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: orderController.filteredOrders.length,
        itemBuilder: (context, index) {
          return OrderCard(
            order: orderController.filteredOrders[index],
          );
        },
      );
    });
  }
}