class Validators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
  
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    String pattern = r'^[+]?[1-9]?[0-9]{7,15}$';
    RegExp regExp = RegExp(pattern);
    
    if (!regExp.hasMatch(value)) {
      return 'Enter a valid phone number';
    }
    return null;
  }
  
  static String? validateNumeric(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    double? numValue = double.tryParse(value);
    if (numValue == null || numValue <= 0) {
      return '$fieldName must be a positive number';
    }
    return null;
  }
  
  static String? validateOrderValue(String? value) {
    if (value == null || value.isEmpty) {
      return 'Order value is required';
    }
    
    double? orderValue = double.tryParse(value);
    if (orderValue == null || orderValue <= 0) {
      return 'Order value must be a positive number';
    }
    return null;
  }
  
  static String? validateDate(DateTime? date) {
    if (date == null) {
      return 'Delivery date is required';
    }
    
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime selectedDate = DateTime(date.year, date.month, date.day);
    
    if (selectedDate.isBefore(today)) {
      return 'Delivery date cannot be in the past';
    }
    return null;
  }
}