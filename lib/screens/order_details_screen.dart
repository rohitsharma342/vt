import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/order_controller.dart';
import '../models/order.dart';
import '../utils/constants.dart';
import '../widgets/video_recorder.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  
  OrderDetailsScreen({required this.orderId});
  
  @override
  _OrderDetailsScreenState createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final OrderController orderController = Get.find<OrderController>();
  Order? order;
  String? selectedStatus;
  
  @override
  void initState() {
    super.initState();
    _loadOrder();
  }
  
  void _loadOrder() {
    order = orderController.getOrderById(widget.orderId);
    selectedStatus = order?.status;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Order Not Found')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppColors.secondary),
              SizedBox(height: 16),
              Text(
                'Order not found',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Order ${order!.orderNumber}'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadOrder,
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildStatusCard(),
          SizedBox(height: 16),
          _buildCustomerInfoCard(),
          SizedBox(height: 16),
          _buildOrderInfoCard(),
          SizedBox(height: 16),
          _buildMeasurementsCard(),
          SizedBox(height: 16),
          _buildVideoCard(),
        ],
      ),
    );
  }
  
  Widget _buildStatusCard() {
    return Container(
      padding: EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Status',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: OrderStatus.getStatusColor(order!.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: OrderStatus.getStatusColor(order!.status),
                  ),
                ),
                child: Text(
                  order!.status,
                  style: TextStyle(
                    color: OrderStatus.getStatusColor(order!.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Spacer(),
              DropdownButton<String>(
                value: selectedStatus,
                underline: SizedBox(),
                items: OrderStatus.getAllStatuses().map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newStatus) {
                  if (newStatus != null && newStatus != order!.status) {
                    setState(() {
                      selectedStatus = newStatus;
                    });
                    orderController.updateOrderStatus(order!.id, newStatus);
                    _loadOrder();
                    Get.snackbar(
                      'Success',
                      'Order status updated to $newStatus',
                      backgroundColor: AppColors.success,
                      colorText: Colors.white,
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildCustomerInfoCard() {
    return Container(
      padding: EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 16),
          _buildInfoRow(Icons.person, 'Name', order!.customerName),
          SizedBox(height: 8),
          _buildInfoRow(Icons.phone, 'Phone', order!.phoneNumber),
          SizedBox(height: 8),
          _buildInfoRow(Icons.local_shipping, 'Delivery Type', order!.deliveryType),
          if (order!.address != null) ..[
            SizedBox(height: 8),
            _buildInfoRow(Icons.location_on, 'Address', order!.address!),
          ],
        ],
      ),
    );
  }
  
  Widget _buildOrderInfoCard() {
    return Container(
      padding: EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 16),
          _buildInfoRow(Icons.receipt, 'Order Number', order!.orderNumber),
          SizedBox(height: 8),
          _buildInfoRow(Icons.attach_money, 'Order Value', '$${order!.orderValue.toStringAsFixed(2)}'),
          SizedBox(height: 8),
          _buildInfoRow(Icons.calendar_today, 'Delivery Date', DateFormat('MMM dd, yyyy').format(order!.deliveryDate)),
          SizedBox(height: 8),
          _buildInfoRow(Icons.schedule, 'Created On', DateFormat('MMM dd, yyyy - hh:mm a').format(order!.createdAt)),
        ],
      ),
    );
  }
  
  Widget _buildMeasurementsCard() {
    return Container(
      padding: EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Measurements',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 16),
          _buildMeasurementSection('Upper Body', {
            'Collar': order!.measurements.collar,
            'Shoulder': order!.measurements.shoulder,
            'Chest': order!.measurements.chest,
            'Waist': order!.measurements.waist,
            'Hips': order!.measurements.hips,
            'Sleeve Length': order!.measurements.sleeveLength,
          }),
          SizedBox(height: 16),
          _buildMeasurementSection('Length', {
            'Length Front': order!.measurements.lengthFront,
            'Length Back': order!.measurements.lengthBack,
            'Length Overall': order!.measurements.lengthOverall,
          }),
          SizedBox(height: 16),
          _buildMeasurementSection('Pants', {
            'Pants Waist': order!.measurements.pantsWaist,
            'Pants Hips': order!.measurements.pantsHips,
            'Thigh': order!.measurements.thigh,
            'Rise (U)': order!.measurements.rise,
            'Pants Length': order!.measurements.pantsLength,
            'Knee': order!.measurements.knee,
            'Bottom': order!.measurements.bottom,
            'Calf': order!.measurements.calf,
          }),
        ],
      ),
    );
  }
  
  Widget _buildMeasurementSection(String title, Map<String, double?> measurements) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: measurements.entries
              .where((entry) => entry.value != null)
              .map((entry) => Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.light,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      '${entry.key}: ${entry.value!.toStringAsFixed(1)}"',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.dark,
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
  
  Widget _buildVideoCard() {
    return Container(
      padding: EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Video Documentation',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 16),
          VideoRecorder(
            orderId: order!.id,
            existingVideoPath: order!.videoPath,
            onVideoUploaded: (String videoPath) {
              orderController.updateOrderVideo(order!.id, videoPath);
              _loadOrder();
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.secondary),
        SizedBox(width: 12),
        Text(
          '$label:',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: AppColors.secondary,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: AppColors.dark,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}