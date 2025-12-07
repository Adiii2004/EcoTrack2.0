// lib/model/seller_dashboard_data.dart

import 'product_model.dart';
import 'order_model.dart';

class SellerDashboardData {
  final int totalProducts;
  final int activeOrdersCount;
  final double totalEarnings;
  final int lowStockCount;
  final List<Product> lowStockProducts;
  final List<SellerOrderModel> recentOrders;

  SellerDashboardData({
    this.totalProducts = 0,
    this.activeOrdersCount = 0,
    this.totalEarnings = 0.0,
    this.lowStockCount = 0,
    this.lowStockProducts = const [],
    this.recentOrders = const [],
  });
}
