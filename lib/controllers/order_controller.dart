import 'package:get/get.dart';
import '../models/order.dart';
import '../controllers/data_service.dart';

class OrderController extends GetxController {
  final DataService _dataService = Get.put(DataService());
  
  final RxList<Order> orders = <Order>[].obs;
  final RxList<Order> filteredOrders = <Order>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
    
    // Listen to data service changes
    ever(_dataService.isLoading, (loading) => isLoading.value = loading);
    ever(_dataService.error, (err) => error.value = err);
  }

  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      await _dataService.fetchOrders();
      orders.value = _dataService.getOrdersSummary();
      filteredOrders.value = orders;
      
    } catch (e) {
      error.value = 'Failed to load orders: $e';
      print('Error loading orders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchOrders(String query) async {
    try {
      searchQuery.value = query;
      
      if (query.isEmpty) {
        await loadOrders();
        _applyStatusFilter();
        return;
      }
      
      isLoading.value = true;
      final searchResults = await _dataService.searchOrders(query);
      orders.value = searchResults;
      _applyStatusFilter();
      
    } catch (e) {
      error.value = 'Failed to search orders: $e';
      print('Error searching orders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> filterByStatus(String status) async {
    try {
      selectedStatus.value = status;
      
      if (searchQuery.value.isNotEmpty) {
        // If there's a search query, apply status filter to search results
        _applyStatusFilter();
      } else {
        // Otherwise, fetch filtered data from database
        isLoading.value = true;
        final filteredResults = await _dataService.filterOrdersByStatus(status);
        orders.value = filteredResults;
        filteredOrders.value = orders;
      }
      
    } catch (e) {
      error.value = 'Failed to filter orders: $e';
      print('Error filtering orders: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  void _applyStatusFilter() {
    if (selectedStatus.value == 'All') {
      filteredOrders.value = orders;
    } else {
      filteredOrders.value = orders.where((order) => order.status == selectedStatus.value).toList();
    }
  }

  Future<void> addOrder(Order order) async {
    try {
      await _dataService.addOrder(order);
      await loadOrders();
    } catch (e) {
      error.value = 'Failed to add order: $e';
      throw e;
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      Order? order = await _dataService.getOrderById(orderId);
      if (order != null) {
        Order updatedOrder = order.copyWith(status: newStatus);
        await _dataService.updateOrder(updatedOrder);
        await loadOrders();
      }
    } catch (e) {
      error.value = 'Failed to update order status: $e';
      throw e;
    }
  }

  Future<void> updateOrderVideo(String orderId, String videoPath) async {
    try {
      Order? order = await _dataService.getOrderById(orderId);
      if (order != null) {
        Order updatedOrder = order.copyWith(videoPath: videoPath);
        await _dataService.updateOrder(updatedOrder);
        await loadOrders();
      }
    } catch (e) {
      error.value = 'Failed to update order video: $e';
      throw e;
    }
  }

  Future<Order?> getOrderById(String id) async {
    try {
      return await _dataService.getOrderById(id);
    } catch (e) {
      error.value = 'Failed to get order: $e';
      return null;
    }
  }

  String generateOrderNumber() {
    return _dataService.generateOrderNumber();
  }

  Future<void> deleteOrder(String orderId) async {
    try {
      await _dataService.deleteOrder(orderId);
      await loadOrders();
    } catch (e) {
      error.value = 'Failed to delete order: $e';
      throw e;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedStatus.value = 'All';
    loadOrders();
  }

  // Computed properties
  int get totalOrders => orders.length;
  int get pendingOrders => orders.where((order) => order.status == 'Pending').length;
  int get inProgressOrders => orders.where((order) => order.status == 'In Progress').length;
  int get completedOrders => orders.where((order) => order.status == 'Completed').length;
  
  // Refresh method for pull-to-refresh
  Future<void> refresh() async {
    await loadOrders();
  }
}