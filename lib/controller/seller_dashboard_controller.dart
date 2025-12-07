import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../model/product_model.dart' hide Usernamemodel;
import '../model/usernamemodel.dart';

class SellerDashboardController extends ChangeNotifier {
  final Usernamemodel? usernamemodelObj;

  SellerDashboardData _data = SellerDashboardData.initial();
  bool _isLoading = true;

  // Real-time changes manage करण्यासाठी Subscription
  StreamSubscription<QuerySnapshot>? _productSubscription;

  SellerDashboardData get data => _data;
  bool get isLoading => _isLoading;

  SellerDashboardController({required this.usernamemodelObj}) {
    // Controller Initialize झाल्यावर लगेच Real-time Listening सुरू करा
    startListeningForProducts();
  }

  /// Real-time Listener वापरून Seller's Products, Orders, Earnings, आणि Stock Status Fetch करते.
  void startListeningForProducts() {
    final sellerEmail = usernamemodelObj?.email ?? '';

    if (sellerEmail.isEmpty) {
      _isLoading = false;
      notifyListeners();
      print('Error: Seller email is empty. Cannot start listening.');
      return;
    }

    // जुने Subscription (असल्यास) रद्द करा
    _productSubscription?.cancel();
    _isLoading = true;
    notifyListeners();

    // 'snapshots()' वापरून रियल-टाईम लिसनर सुरू करा
    _productSubscription = FirebaseFirestore.instance
        .collection('products')
        .where('sellerEmail', isEqualTo: sellerEmail)
        .snapshots()
        .listen(
          (querySnapshot) {
            // डेटा ऍग्रीगेशन लॉजिक
            List<Product> fetchedProducts = [];
            num activeOrders = 0;
            double earnings = 0.0;
            num lowStock = 0;
            List<Product> lowStockList = [];

            for (var doc in querySnapshot.docs) {
              final data = doc.data() as Map<String, dynamic>;

              final activeOrderCount = data['activeOrder'] ?? 0;
              final earning = (data['earning'] ?? 0).toDouble();
              final productStock = data['productStock'] ?? 0;

              // 1. Active Orders Count (Total of all activeOrder fields)
              activeOrders += activeOrderCount;

              // 2. Total Earnings (Total of all earning fields)
              earnings += earning;

              // Product Model creation
              final product = Product.fromFirestore(data, doc.id);

              // 3. Low Stock Count (Stock < 10)
              if (productStock < 10) {
                lowStock += 1;
                lowStockList.add(product);
              }

              fetchedProducts.add(product);
            }

            // 4. Total Products Count
            final totalProductsCount = fetchedProducts.length;

            // New data model update
            _data = SellerDashboardData(
              totalProducts: totalProductsCount,
              activeOrdersCount: activeOrders,
              totalEarnings: earnings,
              lowStockCount: lowStock,
              allProductsData: fetchedProducts,
              lowStockProducts: lowStockList,
            );

            _isLoading = false;
            // UI update करण्यासाठी notifyListeners() कॉल करा
            notifyListeners();
          },
          onError: (error) {
            print("Error streaming products: $error");
            _data = SellerDashboardData.initial();
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  // Controller बंद झाल्यावर Stream बंद करणे महत्वाचे आहे.
  @override
  void dispose() {
    _productSubscription?.cancel();
    super.dispose();
  }
}
