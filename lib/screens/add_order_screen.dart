import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/order_controller.dart';
import '../models/order.dart';
import '../models/measurement.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/measurement_input.dart';
import 'order_details_screen.dart';

class AddOrderScreen extends StatefulWidget {
  @override
  _AddOrderScreenState createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final OrderController orderController = Get.find<OrderController>();
  
  final _orderNumberController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _orderValueController = TextEditingController();
  
  String _selectedDeliveryType = DeliveryType.pickup;
  DateTime? _selectedDeliveryDate;
  
  final Map<String, TextEditingController> _measurementControllers = {};
  
  @override
  void initState() {
    super.initState();
    _orderNumberController.text = orderController.generateOrderNumber();
    _initializeMeasurementControllers();
  }
  
  void _initializeMeasurementControllers() {
    final measurements = [
      'collar', 'shoulder', 'chest', 'waist', 'hips', 'sleeveLength',
      'lengthFront', 'lengthBack', 'lengthOverall', 'pantsWaist',
      'pantsHips', 'thigh', 'rise', 'pantsLength', 'knee', 'bottom', 'calf'
    ];
    
    for (String measurement in measurements) {
      _measurementControllers[measurement] = TextEditingController();
    }
  }
  
  @override
  void dispose() {
    _orderNumberController.dispose();
    _customerNameController.dispose();
    _phoneNumberController.dispose();
    _addressController.dispose();
    _orderValueController.dispose();
    _measurementControllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Add New Order'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            _buildSectionHeader('Customer Information'),
            _buildCustomerInfoSection(),
            SizedBox(height: 24),
            _buildSectionHeader('Delivery Details'),
            _buildDeliverySection(),
            SizedBox(height: 24),
            _buildSectionHeader('Measurements'),
            _buildMeasurementsSection(),
            SizedBox(height: 24),
            _buildSectionHeader('Order Information'),
            _buildOrderInfoSection(),
            SizedBox(height: 32),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
  
  Widget _buildCustomerInfoSection() {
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
        children: [
          TextFormField(
            controller: _orderNumberController,
            decoration: InputDecoration(
              labelText: 'Order Number',
              prefixIcon: Icon(Icons.receipt),
            ),
            enabled: false,
          ),
          SizedBox(height: 16),
          TextFormField(
            controller: _customerNameController,
            decoration: InputDecoration(
              labelText: 'Customer Name',
              prefixIcon: Icon(Icons.person),
            ),
            validator: (value) => Validators.validateRequired(value, 'Customer Name'),
          ),
          SizedBox(height: 16),
          TextFormField(
            controller: _phoneNumberController,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              prefixIcon: Icon(Icons.phone),
            ),
            keyboardType: TextInputType.phone,
            validator: Validators.validatePhone,
          ),
        ],
      ),
    );
  }
  
  Widget _buildDeliverySection() {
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
        children: [
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: Text('Store Pick-up'),
                  value: DeliveryType.pickup,
                  groupValue: _selectedDeliveryType,
                  onChanged: (value) {
                    setState(() {
                      _selectedDeliveryType = value!;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: Text('Shipping'),
                  value: DeliveryType.shipping,
                  groupValue: _selectedDeliveryType,
                  onChanged: (value) {
                    setState(() {
                      _selectedDeliveryType = value!;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
              ),
            ],
          ),
          if (_selectedDeliveryType == DeliveryType.shipping) ...[
            SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'Shipping Address',
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 3,
              validator: _selectedDeliveryType == DeliveryType.shipping
                  ? (value) => Validators.validateRequired(value, 'Address')
                  : null,
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildMeasurementsSection() {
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
        children: [
          MeasurementInput(
            title: 'Upper Body',
            measurements: {
              'Collar': _measurementControllers['collar']!,
              'Shoulder': _measurementControllers['shoulder']!,
              'Chest': _measurementControllers['chest']!,
              'Waist': _measurementControllers['waist']!,
              'Hips': _measurementControllers['hips']!,
              'Sleeve Length': _measurementControllers['sleeveLength']!,
            },
          ),
          SizedBox(height: 16),
          MeasurementInput(
            title: 'Length Measurements',
            measurements: {
              'Length Front': _measurementControllers['lengthFront']!,
              'Length Back': _measurementControllers['lengthBack']!,
              'Length Overall': _measurementControllers['lengthOverall']!,
            },
          ),
          SizedBox(height: 16),
          MeasurementInput(
            title: 'Pants Measurements',
            measurements: {
              'Pants Waist': _measurementControllers['pantsWaist']!,
              'Pants Hips': _measurementControllers['pantsHips']!,
              'Thigh': _measurementControllers['thigh']!,
              'Rise (U)': _measurementControllers['rise']!,
              'Pants Length': _measurementControllers['pantsLength']!,
              'Knee': _measurementControllers['knee']!,
              'Bottom': _measurementControllers['bottom']!,
              'Calf': _measurementControllers['calf']!,
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildOrderInfoSection() {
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
        children: [
          TextFormField(
            controller: _orderValueController,
            decoration: InputDecoration(
              labelText: 'Order Value',
              prefixIcon: Icon(Icons.attach_money),
              suffixText: 'USD',
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            validator: Validators.validateOrderValue,
          ),
          SizedBox(height: 16),
          ListTile(
            leading: Icon(Icons.calendar_today, color: AppColors.primary),
            title: Text(_selectedDeliveryDate == null
                ? 'Select Delivery Date'
                : 'Delivery: ${DateFormat('MMM dd, yyyy').format(_selectedDeliveryDate!)}'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: _selectDeliveryDate,
            tileColor: Colors.grey.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _submitOrder,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Create Order',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
  
  void _selectDeliveryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.dark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDeliveryDate) {
      setState(() {
        _selectedDeliveryDate = picked;
      });
    }
  }
  
  void _submitOrder() {
    if (_formKey.currentState!.validate()) {
      if (_selectedDeliveryDate == null) {
        Get.snackbar(
          'Error',
          'Please select a delivery date',
          backgroundColor: AppColors.danger,
          colorText: Colors.white,
        );
        return;
      }
      
      final order = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        orderNumber: _orderNumberController.text,
        customerName: _customerNameController.text,
        phoneNumber: _phoneNumberController.text,
        deliveryType: _selectedDeliveryType,
        address: _selectedDeliveryType == DeliveryType.shipping
            ? _addressController.text
            : null,
        measurements: Measurement(
          collar: double.tryParse(_measurementControllers['collar']!.text),
          shoulder: double.tryParse(_measurementControllers['shoulder']!.text),
          chest: double.tryParse(_measurementControllers['chest']!.text),
          waist: double.tryParse(_measurementControllers['waist']!.text),
          hips: double.tryParse(_measurementControllers['hips']!.text),
          sleeveLength: double.tryParse(_measurementControllers['sleeveLength']!.text),
          lengthFront: double.tryParse(_measurementControllers['lengthFront']!.text),
          lengthBack: double.tryParse(_measurementControllers['lengthBack']!.text),
          lengthOverall: double.tryParse(_measurementControllers['lengthOverall']!.text),
          pantsWaist: double.tryParse(_measurementControllers['pantsWaist']!.text),
          pantsHips: double.tryParse(_measurementControllers['pantsHips']!.text),
          thigh: double.tryParse(_measurementControllers['thigh']!.text),
          rise: double.tryParse(_measurementControllers['rise']!.text),
          pantsLength: double.tryParse(_measurementControllers['pantsLength']!.text),
          knee: double.tryParse(_measurementControllers['knee']!.text),
          bottom: double.tryParse(_measurementControllers['bottom']!.text),
          calf: double.tryParse(_measurementControllers['calf']!.text),
        ),
        orderValue: double.parse(_orderValueController.text),
        deliveryDate: _selectedDeliveryDate!,
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
      );
      
      orderController.addOrder(order);
      
      Get.snackbar(
        'Success',
        'Order created successfully',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
      
      Get.off(() => OrderDetailsScreen(orderId: order.id));
    }
  }
}