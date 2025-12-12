import '../models/order.dart';
import '../models/measurement.dart';
import '../utils/constants.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  List<Order> _orders = [];

  List<Order> get orders => _orders;

  void initializeDummyData() {
    _orders = [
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
      Order(
        id: '003',
        orderNumber: 'ORD003',
        customerName: 'Mike Johnson',
        phoneNumber: '+1122334455',
        deliveryType: DeliveryType.pickup,
        measurements: Measurement(
          collar: 17.0,
          shoulder: 19.0,
          chest: 44.0,
          waist: 38.0,
          hips: 42.0,
          sleeveLength: 25.0,
          lengthFront: 29.0,
          lengthBack: 31.0,
          lengthOverall: 44.0,
          pantsWaist: 36.0,
          pantsHips: 40.0,
          thigh: 25.0,
          rise: 11.5,
          pantsLength: 44.0,
          knee: 19.0,
          bottom: 17.0,
          calf: 16.0,
        ),
        orderValue: 599.99,
        deliveryDate: DateTime.now().add(Duration(days: 14)),
        status: OrderStatus.completed,
        createdAt: DateTime.now().subtract(Duration(days: 10)),
      ),
    ];
  }

  void addOrder(Order order) {
    _orders.add(order);
  }

  void updateOrder(Order updatedOrder) {
    int index = _orders.indexWhere((order) => order.id == updatedOrder.id);
    if (index != -1) {
      _orders[index] = updatedOrder;
    }
  }

  Order? getOrderById(String id) {
    try {
      return _orders.firstWhere((order) => order.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Order> searchOrders(String query) {
    if (query.isEmpty) return _orders;
    
    return _orders.where((order) {
      return order.orderNumber.toLowerCase().contains(query.toLowerCase()) ||
             order.customerName.toLowerCase().contains(query.toLowerCase()) ||
             order.phoneNumber.contains(query);
    }).toList();
  }

  List<Order> filterOrdersByStatus(String status) {
    if (status.isEmpty || status == 'All') return _orders;
    return _orders.where((order) => order.status == status).toList();
  }

  List<Order> getOrdersSummary() {
    return _orders;
  }

  String generateOrderNumber() {
    int nextNumber = _orders.length + 1;
    return 'ORD${nextNumber.toString().padLeft(3, '0')}';
  }
}