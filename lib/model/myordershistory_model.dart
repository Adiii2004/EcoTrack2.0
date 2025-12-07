// myordershistory.dart (Or a separate model file)
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String orderId;
  final String productName;
  final double price;
  final String orderDate;
  final String status;
  final String imageUrl;

  OrderModel({
    required this.orderId,
    required this.productName,
    required this.price,
    required this.orderDate,
    required this.status,
    required this.imageUrl,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    // Handle status mapping (default to 'In Progress' if missing)
    String status = data?['orderStatus'] ?? 'In Progress';

    // Get total price
    double price = (data?['totalPrice'] as num?)?.toDouble() ?? 0.0;

    // Convert DateTime/Timestamp to a readable date string
    String dateString = 'N/A';
    if (data?['createdAt'] is Timestamp) {
      dateString = (data!['createdAt'] as Timestamp)
          .toDate()
          .toString()
          .substring(0, 10);
    } else if (data?['createdAt'] is DateTime) {
      dateString = (data!['createdAt'] as DateTime).toString().substring(0, 10);
    }

    return OrderModel(
      orderId: data?['orderId'] ?? '#ERR-ID',
      productName: data?['productName'] ?? 'Unknown Product',
      price: price,
      orderDate: dateString,
      status: status,
      imageUrl: data?['productImage'] ?? 'https://via.placeholder.com/150',
    );
  }
}
