// lib/model/seller_product_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

// 🔥 RENAME: Renamed Product class to SellerProduct
class SellerProduct {
  final String id;
  final String name;
  final String image;
  final double price;
  final String status;
  final int stock;
  final String category;
  final String description;
  final double discount;
  final bool deliveryAvailable;
  final String sellerEmail;

  SellerProduct({
    required this.id,
    required this.name,
    this.image = '',
    required this.price,
    this.status = 'In Stock',
    required this.stock,
    required this.category,
    this.description = '',
    this.discount = 0.0,
    this.deliveryAvailable = true,
    this.sellerEmail = '',
  });

  // 🔥 FIX & UPDATE: Factory constructor to create SellerProduct from DocumentSnapshot
  factory SellerProduct.fromFirestore(DocumentSnapshot doc) {
    // Cast data safely
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // Convert num to necessary types safely
    final price = (data['productPrice'] as num?)?.toDouble() ?? 0.0;
    final stock = (data['productStock'] as num?)?.toInt() ?? 0;
    final discount = (data['productDiscount'] as num?)?.toDouble() ?? 0.0;

    final currentStatus = _calculateStatus(stock);

    return SellerProduct(
      id: doc.id, // Using Document ID
      name: data['productName'] ?? 'Unknown Product',
      image: data['productPhoto'] ?? '',
      price: price,
      stock: stock,
      category: data['productCategory'] ?? 'Uncategorized',
      description: data['productDescription'] ?? '',
      discount: discount,
      deliveryAvailable: data['deliveryAvailable'] ?? true,
      sellerEmail: data['sellerEmail'] ?? '',
      status: currentStatus,
    );
  }

  // Convert Product to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'productName': name,
      'productPhoto': image,
      'productPrice': price,
      'productStock': stock,
      'productCategory': category,
      'productDescription': description,
      'productDiscount': discount,
      'deliveryAvailable': deliveryAvailable,
      'sellerEmail': sellerEmail,
    };
  }

  // Calculate status based on stock
  static String _calculateStatus(int stock) {
    if (stock == 0) return 'Out of Stock';
    if (stock > 0 && stock <= 5) return 'Low Stock';
    return 'In Stock';
  }

  // Copy with method for updating fields
  SellerProduct copyWith({
    String? id,
    String? name,
    String? image,
    double? price,
    String? status,
    int? stock,
    String? category,
    String? description,
    double? discount,
    bool? deliveryAvailable,
    String? sellerEmail,
  }) {
    return SellerProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      price: price ?? this.price,
      status: status ?? this.status,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      description: description ?? this.description,
      discount: discount ?? this.discount,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
      sellerEmail: sellerEmail ?? this.sellerEmail,
    );
  }
}
