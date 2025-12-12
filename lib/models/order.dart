import 'measurement.dart';

class Order {
  String id;
  String orderNumber;
  String customerName;
  String phoneNumber;
  String deliveryType;
  String? address;
  Measurement measurements;
  double orderValue;
  DateTime deliveryDate;
  String status;
  DateTime createdAt;
  String? videoPath;

  Order({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.phoneNumber,
    required this.deliveryType,
    this.address,
    required this.measurements,
    required this.orderValue,
    required this.deliveryDate,
    required this.status,
    required this.createdAt,
    this.videoPath,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'customerName': customerName,
      'phoneNumber': phoneNumber,
      'deliveryType': deliveryType,
      'address': address,
      'measurements': measurements.toJson(),
      'orderValue': orderValue,
      'deliveryDate': deliveryDate.toIso8601String(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'videoPath': videoPath,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderNumber: json['orderNumber'],
      customerName: json['customerName'],
      phoneNumber: json['phoneNumber'],
      deliveryType: json['deliveryType'],
      address: json['address'],
      measurements: Measurement.fromJson(json['measurements']),
      orderValue: json['orderValue'].toDouble(),
      deliveryDate: DateTime.parse(json['deliveryDate']),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      videoPath: json['videoPath'],
    );
  }

  Order copyWith({
    String? id,
    String? orderNumber,
    String? customerName,
    String? phoneNumber,
    String? deliveryType,
    String? address,
    Measurement? measurements,
    double? orderValue,
    DateTime? deliveryDate,
    String? status,
    DateTime? createdAt,
    String? videoPath,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      deliveryType: deliveryType ?? this.deliveryType,
      address: address ?? this.address,
      measurements: measurements ?? this.measurements,
      orderValue: orderValue ?? this.orderValue,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      videoPath: videoPath ?? this.videoPath,
    );
  }
}