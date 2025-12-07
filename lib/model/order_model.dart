// lib/model/order_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class SellerOrderModel {
  final String orderId;
  final String productName;
  final String userEmail;
  final double totalPrice;
  final int quantity;
  final String orderStatus;
  final DateTime createdAt;
  final String productImage;
  final String productId;
  final String customerName;

  SellerOrderModel({
    required this.orderId,
    required this.productName,
    required this.userEmail,
    required this.totalPrice,
    required this.quantity,
    required this.orderStatus,
    required this.createdAt,
    required this.productImage,
    required this.productId,
    required this.customerName,
  });

  factory SellerOrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Convert Timestamp to DateTime
    DateTime createdDate;
    if (data['createdAt'] is Timestamp) {
      createdDate = (data['createdAt'] as Timestamp).toDate();
    } else {
      createdDate = DateTime.now(); // Fallback
    }

    // Ensure all numeric fields are read as double/int safely
    final price = (data['totalPrice'] as num?)?.toDouble() ?? 0.0;
    final qty = (data['quantity'] as num?)?.toInt() ?? 1;

    return SellerOrderModel(
      orderId: data['orderId'] ?? doc.id.substring(0, 8),
      productName: data['productName'] ?? 'Unknown Product',
      userEmail: data['userEmail'] ?? 'N/A',
      totalPrice: price,
      quantity: qty,
      orderStatus: data['orderStatus'] ?? 'In Progress',
      createdAt: createdDate,
      productImage: data['productImage'] ?? '',
      productId: data['productId'] ?? doc.id,
      customerName: data['customerName'] ?? 'Customer',
    );
  }

  // Helper to format date
  String get formattedDate =>
      '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';
}
