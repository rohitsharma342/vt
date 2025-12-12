import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFbd8600);
  static const Color secondary = Color(0xFF6C757D);
  static const Color success = Color(0xFF28A745);
  static const Color warning = Color(0xFFFFC107);
  static const Color danger = Color(0xFFDC3545);
  static const Color info = Color(0xFF17A2B8);
  static const Color light = Color(0xFFF8F9FA);
  static const Color dark = Color(0xFF343A40);
  static const Color background = Color(0xFFFAFAFA);
}

class AppStrings {
  static const String appName = 'VT';
  static const String tagline = 'Made With BrainBox';
  static const String dashboard = 'Dashboard';
  static const String addNewOrder = 'Add New Order';
  static const String orderDetails = 'Order Details';
  static const String searchFilter = 'Search & Filter';
  static const String customerInfo = 'Customer Information';
  static const String measurements = 'Measurements';
  static const String orderInfo = 'Order Information';
}

class OrderStatus {
  static const String pending = 'Pending';
  static const String inProgress = 'In Progress';
  static const String completed = 'Completed';
  static const String delivered = 'Delivered';
  static const String cancelled = 'Cancelled';
  
  static List<String> getAllStatuses() {
    return [pending, inProgress, completed, delivered, cancelled];
  }
  
  static Color getStatusColor(String status) {
    switch (status) {
      case pending:
        return AppColors.warning;
      case inProgress:
        return AppColors.info;
      case completed:
        return AppColors.success;
      case delivered:
        return AppColors.primary;
      case cancelled:
        return AppColors.danger;
      default:
        return AppColors.secondary;
    }
  }
}

class DeliveryType {
  static const String pickup = 'Store Pick-up';
  static const String shipping = 'Ship to Address';
}