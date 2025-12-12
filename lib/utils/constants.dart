import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFF757575);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color danger = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);
  static const Color light = Color(0xFFF5F5F5);
  static const Color dark = Color(0xFF212121);
  static const Color background = Color(0xFFFAFAFA);
}

class AppStrings {
  static const String appName = 'VT Tailoring Management';
  static const String dashboard = 'Dashboard';
  static const String orders = 'Orders';
  static const String customers = 'Customers';
  static const String measurements = 'Measurements';
  static const String settings = 'Settings';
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
  static const String shipping = 'Shipping';
  
  static List<String> getAllTypes() {
    return [pickup, shipping];
  }
}

class AppConstants {
  static const double defaultPadding = 16.0;
  static const double defaultMargin = 8.0;
  static const double defaultRadius = 8.0;
  static const double cardElevation = 2.0;
  
  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  
  // API endpoints (if needed)
  static const String baseUrl = 'https://api.example.com';
  
  // Storage keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String settingsKey = 'app_settings';
}