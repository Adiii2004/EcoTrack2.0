// lib/model/product_model.dart

class Product {
  final String id;
  final String name;
  final String image;
  final double price;
  final String status;
  final num
  stock; // Changed to 'num' for compatibility with Firestore data (which is usually int or double)
  final String category;
  final String description;
  final double discount; // New Field added
  final bool deliveryAvailable; // New Field added
  final String sellerEmail;

  // Added activeOrder and earning fields to Product model
  // to easily pass product-specific stats from controller.
  final num activeOrders;
  final double earning;

  Product({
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
    this.activeOrders = 0,
    this.earning = 0.0,
  });

  // Factory constructor to create Product from Firestore document
  factory Product.fromFirestore(Map<String, dynamic> data, String documentId) {
    final int productStock = data['productStock'] ?? 0;

    return Product(
      id: documentId,
      name: data['productName'] ?? '',
      image: data['productPhoto'] ?? '',
      price: (data['productPrice'] ?? 0).toDouble(),
      stock: productStock,
      category: data['productCategory'] ?? '',
      description: data['productDescription'] ?? '',
      discount: (data['productDiscount'] ?? 0).toDouble(),
      deliveryAvailable: data['deliveryAvailable'] ?? true,
      sellerEmail: data['sellerEmail'] ?? '',
      activeOrders: data['activeOrder'] ?? 0, // Fetching Active Orders
      earning: (data['earning'] ?? 0).toDouble(), // Fetching Earning
      // Status logic is now slightly modified in the Controller
      // to match your dashboard requirement (stock < 10 for low stock).
      // Here, we maintain a flexible local status calculation.
      status: _calculateStatus(productStock),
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
      // Active Order and Earning are typically updated separately,
      // not uploaded via this method, but included for completeness.
      'activeOrder': activeOrders,
      'earning': earning,
    };
  }

  // Calculate status based on stock
  static String _calculateStatus(num stock) {
    if (stock == 0) return 'Out of Stock';
    // NOTE: If you need 'Low Stock' for stock < 10, change 5 to 10 here as well.
    if (stock > 0 && stock < 10) return 'Low Stock';
    return 'In Stock';
  }

  // Copy with method for updating fields
  Product copyWith({
    String? id,
    String? name,
    String? image,
    double? price,
    String? status,
    num? stock,
    String? category,
    String? description,
    double? discount,
    bool? deliveryAvailable,
    String? sellerEmail,
    num? activeOrders,
    double? earning,
  }) {
    return Product(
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
      activeOrders: activeOrders ?? this.activeOrders,
      earning: earning ?? this.earning,
    );
  }
}

// Assuming this model already exists based on your imports
class Usernamemodel {
  final String? username;
  Usernamemodel({this.username});
}

// Model to hold all aggregated dashboard data (Controller will populate this)
class SellerDashboardData {
  final num totalProducts;
  final num activeOrdersCount;
  final double totalEarnings;
  final num lowStockCount;
  final List<Product> allProductsData;
  final List<Product> lowStockProducts;

  SellerDashboardData({
    required this.totalProducts,
    required this.activeOrdersCount,
    required this.totalEarnings,
    required this.lowStockCount,
    required this.allProductsData,
    required this.lowStockProducts,
  });

  factory SellerDashboardData.initial() {
    return SellerDashboardData(
      totalProducts: 0,
      activeOrdersCount: 0,
      totalEarnings: 0.0,
      lowStockCount: 0,
      allProductsData: [],
      lowStockProducts: [],
    );
  }
}
