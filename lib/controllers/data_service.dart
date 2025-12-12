import 'package:get/get.dart';
import '../models/order.dart';
import '../models/measurement.dart';
import '../utils/constants.dart';
import '../services/supabase_service.dart';

class DataService extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();
  
  final RxList<Order> _orders = <Order>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  
  List<Order> get orders => _orders;
  
  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }
  
  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final response = await _supabaseService.fetchData('orders');
      
      _orders.value = response.map((orderData) {
        // Fetch measurements for each order
        return Order.fromJson(orderData);
      }).toList();
      
    } catch (e) {
      error.value = 'Failed to fetch orders: $e';
      print('Error fetching orders: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> addOrder(Order order) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      // First insert the order
      final orderData = order.toJson();
      orderData.remove('measurements'); // Remove measurements from order data
      
      final insertedOrder = await _supabaseService.insertData('orders', orderData);
      
      // Then insert measurements with order_id
      final measurementData = order.measurements.toJson();
      measurementData['order_id'] = insertedOrder['id'];
      
      await _supabaseService.insertData('measurements', measurementData);
      
      // Refresh orders list
      await fetchOrders();
      
    } catch (e) {
      error.value = 'Failed to add order: $e';
      print('Error adding order: $e');
      throw e;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> updateOrder(Order updatedOrder) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      // Update order
      final orderData = updatedOrder.toJson();
      orderData.remove('measurements');
      
      await _supabaseService.updateData('orders', updatedOrder.id, orderData);
      
      // Update measurements
      final measurementData = updatedOrder.measurements.toJson();
      measurementData['order_id'] = updatedOrder.id;
      
      // Check if measurements exist, update or insert
      final existingMeasurement = await _supabaseService.supabase
          .from('measurements')
          .select()
          .eq('order_id', updatedOrder.id)
          .maybeSingle();
      
      if (existingMeasurement != null) {
        await _supabaseService.updateData('measurements', existingMeasurement['id'], measurementData);
      } else {
        await _supabaseService.insertData('measurements', measurementData);
      }
      
      // Refresh orders list
      await fetchOrders();
      
    } catch (e) {
      error.value = 'Failed to update order: $e';
      print('Error updating order: $e');
      throw e;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<Order?> getOrderById(String id) async {
    try {
      final orderData = await _supabaseService.fetchById('orders', id);
      if (orderData == null) return null;
      
      // Fetch measurements for this order
      final measurementData = await _supabaseService.supabase
          .from('measurements')
          .select()
          .eq('order_id', id)
          .maybeSingle();
      
      if (measurementData != null) {
        orderData['measurements'] = measurementData;
      } else {
        orderData['measurements'] = Measurement().toJson();
      }
      
      return Order.fromJson(orderData);
    } catch (e) {
      print('Error getting order by id: $e');
      return null;
    }
  }
  
  Future<List<Order>> searchOrders(String query) async {
    try {
      if (query.isEmpty) {
        await fetchOrders();
        return _orders;
      }
      
      // Search in multiple columns
      final orderNumberResults = await _supabaseService.searchData('orders', 'order_number', query);
      final customerNameResults = await _supabaseService.searchData('orders', 'customer_name', query);
      final phoneResults = await _supabaseService.searchData('orders', 'phone_number', query);
      
      // Combine and deduplicate results
      final allResults = <Map<String, dynamic>>[];
      allResults.addAll(orderNumberResults);
      
      for (final result in customerNameResults) {
        if (!allResults.any((item) => item['id'] == result['id'])) {
          allResults.add(result);
        }
      }
      
      for (final result in phoneResults) {
        if (!allResults.any((item) => item['id'] == result['id'])) {
          allResults.add(result);
        }
      }
      
      return allResults.map((orderData) => Order.fromJson(orderData)).toList();
      
    } catch (e) {
      error.value = 'Failed to search orders: $e';
      print('Error searching orders: $e');
      return [];
    }
  }
  
  Future<List<Order>> filterOrdersByStatus(String status) async {
    try {
      if (status.isEmpty || status == 'All') {
        await fetchOrders();
        return _orders;
      }
      
      final response = await _supabaseService.filterData('orders', 'status', status);
      return response.map((orderData) => Order.fromJson(orderData)).toList();
      
    } catch (e) {
      error.value = 'Failed to filter orders: $e';
      print('Error filtering orders: $e');
      return [];
    }
  }
  
  List<Order> getOrdersSummary() {
    return _orders;
  }
  
  String generateOrderNumber() {
    int nextNumber = _orders.length + 1;
    return 'ORD${nextNumber.toString().padLeft(3, '0')}';
  }
  
  Future<void> deleteOrder(String id) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      // Delete measurements first (foreign key constraint)
      await _supabaseService.supabase
          .from('measurements')
          .delete()
          .eq('order_id', id);
      
      // Then delete the order
      await _supabaseService.deleteData('orders', id);
      
      // Refresh orders list
      await fetchOrders();
      
    } catch (e) {
      error.value = 'Failed to delete order: $e';
      print('Error deleting order: $e');
      throw e;
    } finally {
      isLoading.value = false;
    }
  }
  
  // Initialize with some dummy data for testing (remove in production)
  Future<void> initializeDummyData() async {
    try {
      // Check if data already exists
      final existingOrders = await _supabaseService.fetchData('orders');
      if (existingOrders.isNotEmpty) {
        print('Data already exists, skipping initialization');
        return;
      }
      
      // Create dummy orders
      final dummyOrders = [
        Order(
          id: '001',
          orderNumber: 'ORD001',
          customerName: 'John Doe',
          phoneNumber: '+1234567890',
          deliveryType: DeliveryType.pickup,
          measurements: Measurement(
            collar: 16.0,
            shoulder: 18.5,
            chest: 42.0,
            waist: 36.0,
            hips: 40.0,
            sleeveLength: 24.0,
            lengthFront: 28.0,
            lengthBack: 30.0,
            lengthOverall: 42.0,
            pantsWaist: 34.0,
            pantsHips: 38.0,
            thigh: 24.0,
            rise: 11.0,
            pantsLength: 42.0,
            knee: 18.0,
            bottom: 16.0,
            calf: 15.0,
          ),
          orderValue: 299.99,
          deliveryDate: DateTime.now().add(Duration(days: 7)),
          status: OrderStatus.pending,
          createdAt: DateTime.now().subtract(Duration(days: 2)),
        ),
        Order(
          id: '002',
          orderNumber: 'ORD002',
          customerName: 'Jane Smith',
          phoneNumber: '+1987654321',
          deliveryType: DeliveryType.shipping,
          address: '123 Main St, City, State 12345',
          measurements: Measurement(
            collar: 14.5,
            shoulder: 16.0,
            chest: 36.0,
            waist: 28.0,
            hips: 38.0,
            sleeveLength: 22.0,
            lengthFront: 26.0,
            lengthBack: 28.0,
            lengthOverall: 38.0,
            pantsWaist: 28.0,
            pantsHips: 36.0,
            thigh: 22.0,
            rise: 10.0,
            pantsLength: 40.0,
            knee: 16.0,
            bottom: 14.0,
            calf: 13.0,
          ),
          orderValue: 450.00,
          deliveryDate: DateTime.now().add(Duration(days: 10)),
          status: OrderStatus.inProgress,
          createdAt: DateTime.now().subtract(Duration(days: 5)),
        ),
      ];
      
      for (final order in dummyOrders) {
        await addOrder(order);
      }
      
    } catch (e) {
      print('Error initializing dummy data: $e');
    }
  }
}