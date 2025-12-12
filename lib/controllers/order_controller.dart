import 'package:get/get.dart';
import '../models/order.dart';
import '../controllers/data_service.dart';

class OrderController extends GetxController {
  final DataService _dataService = DataService();
  
  final RxList<Order> orders = <Order>[].obs;
  final RxList<Order> filteredOrders = <Order>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _dataService.initializeDummyData();
    loadOrders();
  }

  void loadOrders() {
    isLoading.value = true;
    orders.value = _dataService.getOrdersSummary();
    filteredOrders.value = orders;
    isLoading.value = false;
  }

  void searchOrders(String query) {
    searchQuery.value = query;
    _applyFilters();
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
    _applyFilters();
  }

  void _applyFilters() {
    List<Order> result = orders;
    
    if (searchQuery.value.isNotEmpty) {
      result = _dataService.searchOrders(searchQuery.value);
    }
    
    if (selectedStatus.value != 'All') {
      result = result.where((order) => order.status == selectedStatus.value).toList();
    }
    
    filteredOrders.value = result;
  }

  void addOrder(Order order) {
    _dataService.addOrder(order);
    loadOrders();
  }

  void updateOrderStatus(String orderId, String newStatus) {
    Order? order = _dataService.getOrderById(orderId);
    if (order != null) {
      Order updatedOrder = order.copyWith(status: newStatus);
      _dataService.updateOrder(updatedOrder);
      loadOrders();
    }
  }

  void updateOrderVideo(String orderId, String videoPath) {
    Order? order = _dataService.getOrderById(orderId);
    if (order != null) {
      Order updatedOrder = order.copyWith(videoPath: videoPath);
      _dataService.updateOrder(updatedOrder);
      loadOrders();
    }
  }

  Order? getOrderById(String id) {
    return _dataService.getOrderById(id);
  }

  String generateOrderNumber() {
    return _dataService.generateOrderNumber();
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedStatus.value = 'All';
    filteredOrders.value = orders;
  }

  int get totalOrders => orders.length;
  int get pendingOrders => orders.where((order) => order.status == 'Pending').length;
  int get inProgressOrders => orders.where((order) => order.status == 'In Progress').length;
  int get completedOrders => orders.where((order) => order.status == 'Completed').length;
}