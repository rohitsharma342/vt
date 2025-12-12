import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/order_controller.dart';
import '../utils/constants.dart';
import '../widgets/order_card.dart';

class SearchFilterScreen extends StatefulWidget {
  @override
  _SearchFilterScreenState createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final OrderController orderController = Get.find<OrderController>();
  final TextEditingController _searchController = TextEditingController();
  
  String _selectedStatus = 'All';
  DateTimeRange? _selectedDateRange;
  double _minOrderValue = 0;
  double _maxOrderValue = 1000;
  
  @override
  void initState() {
    super.initState();
    _searchController.text = orderController.searchQuery.value;
    _selectedStatus = orderController.selectedStatus.value;
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Search & Filter'),
        actions: [
          TextButton(
            onPressed: _clearAllFilters,
            child: Text(
              'Clear All',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: _buildResultsList(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFilterSection() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          SizedBox(height: 16),
          _buildStatusFilter(),
          SizedBox(height: 16),
          _buildDateRangeFilter(),
          SizedBox(height: 16),
          _buildOrderValueFilter(),
          SizedBox(height: 16),
          _buildApplyButton(),
        ],
      ),
    );
  }
  
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search by order number, customer name, or phone...',
        prefixIcon: Icon(Icons.search, color: AppColors.secondary),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: Icon(Icons.clear, color: AppColors.secondary),
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
              )
            : null,
      ),
      onChanged: (value) => setState(() {}),
    );
  }
  
  Widget _buildStatusFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status Filter',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['All', ...OrderStatus.getAllStatuses()].map((status) {
            return FilterChip(
              label: Text(status),
              selected: _selectedStatus == status,
              onSelected: (selected) {
                setState(() {
                  _selectedStatus = status;
                });
              },
              backgroundColor: Colors.grey.shade100,
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: _selectedStatus == status
                    ? AppColors.primary
                    : AppColors.secondary,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
  
  Widget _buildDateRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date Range Filter',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        SizedBox(height: 8),
        ListTile(
          leading: Icon(Icons.date_range, color: AppColors.primary),
          title: Text(
            _selectedDateRange == null
                ? 'Select Date Range'
                : '${DateFormat('MMM dd').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}',
          ),
          trailing: _selectedDateRange != null
              ? IconButton(
                  icon: Icon(Icons.clear, color: AppColors.secondary),
                  onPressed: () {
                    setState(() {
                      _selectedDateRange = null;
                    });
                  },
                )
              : Icon(Icons.arrow_forward_ios),
          onTap: _selectDateRange,
          tileColor: Colors.grey.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ],
    );
  }
  
  Widget _buildOrderValueFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order Value Range',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Text('\$${_minOrderValue.toInt()}'),
            Expanded(
              child: RangeSlider(
                values: RangeValues(_minOrderValue, _maxOrderValue),
                min: 0,
                max: 1000,
                divisions: 20,
                activeColor: AppColors.primary,
                onChanged: (RangeValues values) {
                  setState(() {
                    _minOrderValue = values.start;
                    _maxOrderValue = values.end;
                  });
                },
              ),
            ),
            Text('\$${_maxOrderValue.toInt()}'),
          ],
        ),
      ],
    );
  }
  
  Widget _buildApplyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _applyFilters,
        child: Text(
          'Apply Filters',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
  
  Widget _buildResultsList() {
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
                Icons.search_off,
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
                'Try adjusting your search criteria',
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
  
  void _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now().add(Duration(days: 365)),
      currentDate: DateTime.now(),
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
    
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }
  
  void _applyFilters() {
    orderController.searchOrders(_searchController.text);
    orderController.filterByStatus(_selectedStatus);
    
    Get.snackbar(
      'Filters Applied',
      'Search and filter criteria have been applied',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
    );
  }
  
  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = 'All';
      _selectedDateRange = null;
      _minOrderValue = 0;
      _maxOrderValue = 1000;
    });
    
    orderController.clearFilters();
    
    Get.snackbar(
      'Filters Cleared',
      'All filters have been cleared',
      backgroundColor: AppColors.info,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
    );
  }
}