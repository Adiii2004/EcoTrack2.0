import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/usernamemodel.dart';
import 'cart_screen.dart';
import 'delivery_Address_screen.dart';
import 'global_cart.dart'; // CartItem आणि globalCart साठी

// ============================================================================
// MAIN NAVIGATION FLOW: Product Detail → Address → Payment
// ============================================================================
class ProductDetailScreenWithParams extends StatefulWidget {
  final String name;
  final String description;
  final String imageUrl;
  final double basePrice;
  final double oldPrice;
  final List<String> features;
  final String category;
  final String storeName;
  final String id;
  final double rating;
  final dynamic heroTag; // 🔥 Firestore Document ID (Product ID, with prefix)

  final Usernamemodel? usernamemodelObj; // 🔥 User ID/Model object

  // Initial arguments passed (will be replaced by fetched data)
  final String productFeature1;
  final String productFeature2;
  final String productFeature3;
  final double productDiscount;
  final String sellerEmail; // 🔥 NEW: Seller Email to pass downstream

  ProductDetailScreenWithParams({
    super.key,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.basePrice,
    required this.oldPrice,
    required this.features,
    required this.category,
    required this.storeName,
    required this.rating,
    required this.heroTag,
    required this.usernamemodelObj,
    this.id = '',
    this.productFeature1 = '',
    this.productFeature2 = '',
    this.productFeature3 = '',
    this.productDiscount = 0.0,
    required this.sellerEmail, // 🔥 NEW: Required sellerEmail
  });

  @override
  State<ProductDetailScreenWithParams> createState() =>
      _ProductDetailScreenWithParamsState();
}

class _ProductDetailScreenWithParamsState
    extends State<ProductDetailScreenWithParams> {
  int _quantity = 1;
  bool _isLoading = true;

  // ✅ State for fetched data
  late double _basePrice;
  late double _productDiscount;
  late double _discountedPrice;
  late double _totalPrice;
  List<String> _fetchedFeatures = []; // ✅ Use list for features
  int _productStock = 0; // 🔥 NEW: State for Product Stock

  // 🔥 NEW HELPER FUNCTION: To extract clean product ID from the hero tag
  // HEAVY FIX: This logic is essential for Firestore Document ID matching
  String getCleanProductId(dynamic heroTag) {
    if (heroTag is String) {
      if (heroTag.startsWith('featured_')) {
        return heroTag.substring('featured_'.length);
      }
      if (heroTag.startsWith('main_grid_')) {
        return heroTag.substring('main_grid_'.length);
      }
    }
    // If no prefix found, assume it is the clean ID or convert to string
    return heroTag.toString();
  }

  // 🔥 Calculation function
  double _calculateDiscountedPrice(double price, double discount) {
    if (discount > 0.0 && discount <= 100.0) {
      return price - (price * discount / 100.0);
    }
    return price;
  }

  // ✅ Enhanced Fetching logic with better feature handling
  Future<void> _fetchProductData() async {
    // FIX: Use clean ID for fetching
    final cleanId = getCleanProductId(widget.heroTag);

    try {
      final docSnapshot =
          await FirebaseFirestore.instance
              .collection('products')
              .doc(cleanId) // 🔥 FIX: Using clean ID here to find the product
              .get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data() as Map<String, dynamic>;

        // ✅ Collect all features dynamically
        List<String> features = [];
        if (data['productFeature1'] != null &&
            data['productFeature1'].toString().trim().isNotEmpty) {
          features.add(data['productFeature1'].toString().trim());
        }
        if (data['productFeature2'] != null &&
            data['productFeature2'].toString().trim().isNotEmpty) {
          features.add(data['productFeature2'].toString().trim());
        }
        if (data['productFeature3'] != null &&
            data['productFeature3'].toString().trim().isNotEmpty) {
          features.add(data['productFeature3'].toString().trim());
        }

        // 🔥 Assign fetched data to state variables
        setState(() {
          _fetchedFeatures = features;

          _productDiscount =
              (data['productDiscount'] as num?)?.toDouble() ?? 0.0;
          _basePrice =
              (data['productPrice'] as num?)?.toDouble() ?? widget.basePrice;

          // 🔥 FIX: Reading product stock as num and converting to int
          _productStock = (data['productStock'] as num?)?.toInt() ?? 0;

          _discountedPrice = _calculateDiscountedPrice(
            _basePrice,
            _productDiscount,
          );
          _totalPrice = _discountedPrice * _quantity;
          _isLoading = false;
        });

        print('✅ Stock Available: $_productStock');
      } else {
        setState(() {
          _isLoading = false;
        });
        print(
          "❌ Error: Product document not found for ID: ${cleanId}",
        ); // Log clean ID
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("❌ Error fetching product details: $e");
    }
  }

  // 🔥 UPDATED: Function to update Firestore using the NEW 'user_carts' root collection
  Future<void> _updateProductCartStatus() async {
    if (widget.heroTag == null ||
        widget.usernamemodelObj == null ||
        widget.usernamemodelObj!.email == null) {
      print(
        '⚠️ Cannot update cart status: Missing product ID or User Email. User Email: ${widget.usernamemodelObj?.email}, Product ID: ${widget.heroTag}',
      );
      return;
    }

    try {
      // FIX: Use email for cart document ID
      final userId = widget.usernamemodelObj!.email;
      final productId = getCleanProductId(widget.heroTag); // FIX: Use clean ID

      // 1. Get a reference to the new 'user_carts' collection document using the User ID
      final userCartDocRef = FirebaseFirestore.instance
          .collection('user_carts') // 🔥 New Root Collection
          .doc(
            userId,
          ); // Use the User Email as the Document ID (assuming it's unique)

      // 2. Prepare the map for the single product being added/updated
      final productData = {
        'discountedPrice': _discountedPrice,
        'basePrice': _basePrice,
        'name': widget.name,
        'imageUrl': widget.imageUrl,
        'category': widget.category,
        'addedAt': FieldValue.serverTimestamp(),
      };

      // 3. Transaction to read current items, update quantity, and write back atomically
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final docSnapshot = await transaction.get(userCartDocRef);

        Map<String, dynamic> items = {};
        int newQuantity = _quantity;

        if (docSnapshot.exists && docSnapshot.data()!.containsKey('items')) {
          // Check if the 'items' field exists and cast it
          items = Map<String, dynamic>.from(
            docSnapshot.data()!['items'] as Map? ?? {},
          );
        }

        // Check if the product already exists in the local map
        if (items.containsKey(productId) && items[productId] is Map) {
          final currentItem = items[productId] as Map<String, dynamic>;
          final currentQuantity = currentItem['quantity'] as int? ?? 0;
          // Add current screen quantity to existing quantity
          newQuantity = currentQuantity + _quantity;
        }

        // Update the item data with the combined quantity and current timestamp
        productData['quantity'] = newQuantity;
        productData['updatedAt'] = FieldValue.serverTimestamp();

        items[productId] = productData;

        // Write the entire updated map back to the document
        transaction.set(userCartDocRef, {
          'userEmail': userId,
          'updatedAt': FieldValue.serverTimestamp(),
          'items': items, // 🔥 The entire map of cart items
        });

        print(
          '✅ Firestore Update SUCCESS: Product ID $productId updated to quantity $newQuantity in user_carts/$userId',
        );
      });
    } catch (e) {
      print('❌ Error updating Firestore cart status in new collection: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _basePrice = widget.basePrice;
    _productDiscount = widget.productDiscount;
    _discountedPrice = _calculateDiscountedPrice(_basePrice, _productDiscount);
    _totalPrice = _discountedPrice * _quantity;
    _fetchProductData();
  }

  void _incrementQuantity() {
    setState(() {
      // 🔥 FIX: Limit quantity to available stock
      if (_quantity < _productStock) {
        _quantity++;
        _totalPrice = _discountedPrice * _quantity;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Only $_productStock items left in stock.')),
        );
      }
    });
  }

  void _decrementQuantity() {
    setState(() {
      if (_quantity > 1) {
        _quantity--;
        _totalPrice = _discountedPrice * _quantity;
      }
    });
  }

  void _showProductImageFullScreen(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder:
            (_, __, ___) => Scaffold(
              backgroundColor: Colors.black.withOpacity(0.9),
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                iconTheme: const IconThemeData(color: Colors.white),
                leading: const SizedBox.shrink(),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              body: Center(
                child: Hero(
                  tag: widget.heroTag,
                  child: InteractiveViewer(
                    panEnabled: true,
                    boundaryMargin: const EdgeInsets.all(20),
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Image.network(widget.imageUrl, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine if the item is currently out of stock
    final isOutOfStock = _productStock <= 0 && !_isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.4),
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.white.withOpacity(0.1)),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.name,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          const AnimatedWavyGradientBackground(),
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height:
                      kToolbarHeight + MediaQuery.of(context).padding.top + 20,
                ),
                _buildGlassyCard(
                  padding: const EdgeInsets.all(16.0),
                  child: Stack(
                    children: [
                      Hero(
                        tag: widget.heroTag,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20.0),
                          child: Image.network(
                            widget.imageUrl,
                            height: 280,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 280,
                                width: double.infinity,
                                color: Colors.grey.shade200,
                                alignment: Alignment.center,
                                child: const CircularProgressIndicator(
                                  color: Colors.green,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: _buildCategoryChip(widget.category),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: () => _showProductImageFullScreen(context),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.fullscreen,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _isLoading
                    ? _buildLoadingCard()
                    : _buildGlassyCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildStoreAndPriceRow(),
                          const SizedBox(height: 16),
                          const Divider(color: Colors.black12, height: 1),
                          const SizedBox(height: 16),
                          Text(
                            'Key Features',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildFeaturesSection(),
                        ],
                      ),
                    ),
                const SizedBox(height: 16),
                _buildGlassyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Product Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade800,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (!_isLoading) _buildFinalActionCard(context),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return _buildGlassyCard(
      child: Container(
        height: 200,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.green),
            const SizedBox(height: 16),
            Text(
              'Loading details from Firebase...',
              style: TextStyle(color: Colors.green.shade700),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ UPDATED: Build the features section using fetched state
  Widget _buildFeaturesSection() {
    if (_fetchedFeatures.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No unique features listed for this product.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.orange.shade800,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children:
          _fetchedFeatures
              .map((f) => _buildFeatureChip(Icons.check_circle_outline, f))
              .toList(),
    );
  }

  Widget _buildFinalActionCard(BuildContext context) {
    // Determine if the item is currently out of stock
    final isOutOfStock = _productStock <= 0 && !_isLoading;

    return _buildGlassyCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quantity',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    isOutOfStock ? 'Out of Stock' : 'Stock: $_productStock',
                    style: TextStyle(
                      fontSize: 14,
                      color: isOutOfStock ? Colors.red : Colors.green.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  // Disable buttons if out of stock
                  _buildQuantityButton(
                    Icons.remove,
                    isOutOfStock ? null : _decrementQuantity,
                  ),
                  SizedBox(
                    width: 40,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder:
                          (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                      child: Text(
                        '$_quantity',
                        key: ValueKey<int>(_quantity),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  _buildQuantityButton(
                    Icons.add,
                    isOutOfStock ? null : _incrementQuantity,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Total Price',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder:
                        (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.5),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                    child: Text(
                      '₹${_totalPrice.toStringAsFixed(0)}',
                      key: ValueKey<double>(_totalPrice),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.green.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: OutlinedButton.icon(
                    onPressed:
                        _isLoading || isOutOfStock
                            ? null
                            : () async {
                              final cartItem = CartItem(
                                name: widget.name,
                                description: widget.description,
                                imagePath: widget.imageUrl,
                                price: _discountedPrice,
                                originalPrice: _basePrice,
                                tags: [widget.category, 'In Stock'],
                                quantity: _quantity,
                                productId: getCleanProductId(
                                  widget.heroTag,
                                ), // 🔥 FIX: Clean ID for Cart
                              );

                              // 1. 🔥 Update Firestore cart status (अगोदर await करा)
                              await _updateProductCartStatus();

                              // 2. Add to the local global cart (for immediate price calculation on next screen)
                              globalCart.add(cartItem);

                              // 3. Navigate to the CartScreen, passing the user object
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => CartScreen(
                                        usernamemodelObj:
                                            widget
                                                .usernamemodelObj, // 🔥 थेट widget मधून User Model पास केले
                                      ),
                                ),
                              );

                              // 4. Show SnackBar
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${widget.name} added to cart!',
                                  ),
                                  backgroundColor: Colors.green,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: Color(0xFF4CAF50),
                      size: 24,
                    ),
                    label: Text(
                      isOutOfStock ? 'Out of Stock' : 'Add to Cart',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF4CAF50),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: const Color(0xFF4CAF50).withOpacity(0.6),
                        width: 1.5,
                      ),
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                      backgroundColor: Colors.white.withOpacity(0.8),
                      foregroundColor: Colors.green.shade600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF689F38).withOpacity(0.7),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ElevatedButton.icon(
                    onPressed:
                        _isLoading || isOutOfStock
                            ? null
                            : () {
                              // 🔥 FIX: Clean the ID before passing to DeliveryAddressScreen
                              final cleanProductId = getCleanProductId(
                                widget.heroTag,
                              );

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => DeliveryAddressScreen(
                                        productName: widget.name,
                                        productImage: widget.imageUrl,
                                        totalPrice: _totalPrice,
                                        quantity: _quantity,
                                        basePrice: _discountedPrice,
                                        usernamemodelObj:
                                            widget
                                                .usernamemodelObj, // 🔥 थेट widget मधून User Model पास केले
                                        productId:
                                            cleanProductId, // 🔥 FIX: Cleaned ID passed
                                        sellerEmail:
                                            widget
                                                .sellerEmail, // 🔥 FIX: Pass Seller Email
                                      ),
                                ),
                              );
                            },
                    icon: const Icon(
                      Icons.check_circle_outline,
                      color: Colors.white,
                      size: 24,
                    ),
                    label: Text(
                      isOutOfStock ? 'Sold Out' : 'Buy Now',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassyCard({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.8),
                width: 1.5,
              ),
              boxShadow: [
                const BoxShadow(
                  color: Color.fromARGB(128, 255, 255, 255),
                  blurRadius: 30,
                  offset: Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.5),
                  offset: const Offset(-5, -5),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.shade50.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade200, width: 1),
      ),
      child: Text(
        category,
        style: TextStyle(
          color: Colors.green.shade900,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStoreAndPriceRow() {
    final bool isDiscounted = _productDiscount > 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          backgroundColor: Colors.green.shade100,
          radius: 25,
          child: Icon(Icons.storefront_outlined, color: Colors.green.shade600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.storeName,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < widget.rating.floor() ? Icons.star : Icons.star_half,
                      color: Colors.amber,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${widget.rating.toStringAsFixed(1)})',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (isDiscounted)
              Text(
                '₹${_basePrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.redAccent,
                  decoration: TextDecoration.lineThrough,
                  fontWeight: FontWeight.w500,
                ),
              ),
            Text(
              '₹${_discountedPrice.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.green.shade600,
              ),
            ),
            if (isDiscounted)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '${_productDiscount.toStringAsFixed(0)}% OFF',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.green.shade100, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: Colors.green.shade700),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: Colors.green.shade800,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color:
              onTap == null
                  ? Colors.grey.shade300
                  : Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.green.shade200, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: onTap == null ? Colors.grey.shade500 : Colors.green.shade700,
          size: 22,
        ),
      ),
    );
  }
}

// ==================== ANIMATED BACKGROUND WIDGET (No functional change) ====================

class AnimatedWavyGradientBackground extends StatefulWidget {
  const AnimatedWavyGradientBackground({super.key});

  @override
  State<AnimatedWavyGradientBackground> createState() =>
      _AnimatedWavyGradientBackgroundState();
}

class _AnimatedWavyGradientBackgroundState
    extends State<AnimatedWavyGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Alignment> _topAlignmentAnimation;
  late Animation<Alignment> _bottomAlignmentAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _topAlignmentAnimation = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.topRight,
          end: Alignment.bottomRight,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.bottomRight,
          end: Alignment.bottomLeft,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.bottomLeft,
          end: Alignment.topLeft,
        ),
        weight: 1,
      ),
    ]).animate(_controller);

    _bottomAlignmentAnimation = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.bottomRight,
          end: Alignment.bottomLeft,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.bottomLeft,
          end: Alignment.topLeft,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Alignment>(
          begin: Alignment.topRight,
          end: Alignment.bottomRight,
        ),
        weight: 1,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: _topAlignmentAnimation.value,
              end: _bottomAlignmentAnimation.value,
              colors: [
                Colors.green.shade50,
                Colors.teal.shade50.withOpacity(0.7),
                Colors.green.shade100.withOpacity(0.5),
                Colors.white,
              ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
        );
      },
    );
  }
}
