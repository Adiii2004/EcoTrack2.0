import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

import '../model/product_model.dart';
import 'addnewproduct_screen.dart';

class MyProductsScreen extends StatefulWidget {
  const MyProductsScreen({super.key});

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late AnimationController _headerAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _selectedFilter = 'All';
  final List<String> _filters = [
    'All',
    'In Stock',
    'Low Stock',
    'Out of Stock',
  ];

  List<Product> _allProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();

    _headerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
    _fetchProducts();
  }

  // 🔥 Fetch Products from Firebase
  Future<void> _fetchProducts() async {
    try {
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final String userEmail = currentUser.email ?? '';

      // Fetch products where sellerEmail matches current user
      final QuerySnapshot snapshot =
          await _firestore
              .collection('products')
              .where('sellerEmail', isEqualTo: userEmail)
              .orderBy('createdAt', descending: true)
              .get();

      List<Product> fetchedProducts = [];

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        // Calculate stock status
        int stock = data['productStock'] ?? 0;
        String status;
        if (stock == 0) {
          status = 'Out of Stock';
        } else if (stock <= 10) {
          status = 'Low Stock';
        } else {
          status = 'In Stock';
        }

        fetchedProducts.add(
          Product(
            id: doc.id, // Firestore document ID
            name: data['productName'] ?? 'Unknown Product',
            image: data['productPhoto'] ?? '📦',
            category: data['productCategory'] ?? 'Other',
            price: (data['productPrice'] ?? 0.0).toDouble(),
            stock: stock,
            description: data['productDescription'] ?? '',
            discount: (data['productDiscount'] ?? 0.0).toDouble(),
            deliveryAvailable: data['deliveryAvailable'] ?? true,
            status: status,
            sellerEmail: data['sellerEmail'] ?? '',
          ),
        );
      }

      setState(() {
        _allProducts = fetchedProducts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Error fetching products: $e', isError: true);
    }
  }

  // Refresh products
  Future<void> _refreshProducts() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchProducts();
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF43A047),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  List<Product> get filteredProducts {
    if (_selectedFilter == 'All') return _allProducts;
    return _allProducts
        .where((product) => product.status == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          AnimatedBuilder(
            animation: _backgroundController,
            builder: (context, child) {
              final t = _backgroundController.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(
                      -1.0 + math.sin(t * 2 * math.pi) * 0.3,
                      -1.0 + math.cos(t * 2 * math.pi) * 0.3,
                    ),
                    end: Alignment(
                      1.0 - math.sin(t * 2 * math.pi) * 0.3,
                      1.0 - math.cos(t * 2 * math.pi) * 0.3,
                    ),
                    colors: [
                      Color.lerp(
                        const Color(0xFFF3F4F9),
                        const Color(0xFFE8EAF6),
                        math.sin(t * math.pi) * 0.5 + 0.5,
                      )!,
                      Color.lerp(
                        const Color(0xFFE3F2FD),
                        const Color(0xFFBBDEFB),
                        math.cos(t * math.pi * 1.3) * 0.5 + 0.5,
                      )!,
                      Color.lerp(
                        const Color(0xFFF1F8FF),
                        const Color(0xFFE1F5FE),
                        math.sin(t * math.pi * 0.7) * 0.5 + 0.5,
                      )!,
                      Color.lerp(
                        const Color(0xFFE8F5E9),
                        const Color(0xFFC8E6C9),
                        math.cos(t * math.pi * 1.7) * 0.5 + 0.5,
                      )!,
                    ],
                    stops: const [0.0, 0.33, 0.66, 1.0],
                  ),
                ),
              );
            },
          ),

          // Floating Orbs
          ...List.generate(15, (index) {
            return AnimatedBuilder(
              animation: _backgroundController,
              builder: (context, child) {
                final t = _backgroundController.value;
                final speed = 0.3 + (index * 0.15);
                final phase = index * 0.628;

                final offsetX = math.sin((t * speed + phase) * 2 * math.pi);
                final offsetY = math.cos(
                  (t * speed * 0.8 + phase * 1.4) * 2 * math.pi,
                );

                final x = size.width * (0.5 + offsetX * 0.45);
                final y = size.height * (0.5 + offsetY * 0.45);

                final orbSize = 80.0 + (index * 25.0);
                final opacity = (0.025 +
                        (0.035 * math.sin((t * 3 + index) * math.pi)))
                    .clamp(0.0, 1.0);

                return Positioned(
                  left: x - orbSize / 2,
                  top: y - orbSize / 2,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: opacity,
                      child: Container(
                        width: orbSize,
                        height: orbSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFF66BB6A).withOpacity(0.4),
                              const Color(0xFF66BB6A).withOpacity(0.15),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.6, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),

          // Main Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _slideAnimation.value),
                    child: Column(
                      children: [
                        _buildPremiumHeader(),
                        _buildFilterSection(),
                        Expanded(
                          child:
                              _isLoading
                                  ? _buildLoadingState()
                                  : RefreshIndicator(
                                    onRefresh: _refreshProducts,
                                    color: const Color(0xFF43A047),
                                    child: _buildProductsList(),
                                  ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Navigate to Add Product Screen
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddNewProductScreen(),
            ),
          );

          // Refresh products if new product was added
          if (result == true) {
            _refreshProducts();
          }
        },
        backgroundColor: const Color(0xFF43A047),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Product',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF43A047)),
          const SizedBox(height: 16),
          Text(
            'Loading products...',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: const Color(0xFF757575),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumHeader() {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return AnimatedBuilder(
      animation: _headerAnimationController,
      builder: (context, child) {
        final t = _headerAnimationController.value;
        return Container(
          padding: EdgeInsets.fromLTRB(
            width * 0.05,
            width * 0.02,
            width * 0.05,
            width * 0.03,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.0 + math.sin(t * 2 * math.pi) * 0.2, -1.0),
              end: Alignment(1.0 + math.cos(t * 2 * math.pi) * 0.2, 1.0),
              colors: [
                Color.lerp(
                  const Color(0xFF2E7D32),
                  const Color(0xFF388E3C),
                  math.sin(t * math.pi) * 0.5 + 0.5,
                )!,
                Color.lerp(
                  const Color(0xFF43A047),
                  const Color(0xFF4CAF50),
                  math.cos(t * math.pi * 1.3) * 0.5 + 0.5,
                )!,
                Color.lerp(
                  const Color(0xFF66BB6A),
                  const Color(0xFF81C784),
                  math.sin(t * math.pi * 0.7) * 0.5 + 0.5,
                )!,
                Color.lerp(
                  const Color(0xFF81C784),
                  const Color(0xFF66BB6A),
                  math.cos(t * math.pi * 1.5) * 0.5 + 0.5,
                )!,
              ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4CAF50).withOpacity(0.35),
                blurRadius: 30,
                offset: const Offset(0, 12),
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: width * 0.06,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "My Products",
                          style: GoogleFonts.poppins(
                            fontSize: width * 0.055,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.2),
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            '📦',
                            style: TextStyle(fontSize: width * 0.04),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${_allProducts.length} total items in inventory",
                      style: GoogleFonts.inter(
                        fontSize: width * 0.035,
                        color: Colors.white.withOpacity(0.95),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.inventory_2_rounded,
                  color: Colors.white,
                  size: width * 0.065,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterSection() {
    final width = MediaQuery.of(context).size.width;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient:
                    isSelected
                        ? const LinearGradient(
                          colors: [
                            Color(0xFF43A047),
                            Color(0xFF66BB6A),
                            Color(0xFF81C784),
                          ],
                        )
                        : null,
                color: isSelected ? null : Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(25),
                border:
                    isSelected
                        ? Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        )
                        : null,
                boxShadow: [
                  BoxShadow(
                    color:
                        isSelected
                            ? const Color(0xFF43A047).withOpacity(0.4)
                            : Colors.black.withOpacity(0.04),
                    blurRadius: isSelected ? 15 : 10,
                    offset: Offset(0, isSelected ? 6 : 4),
                    spreadRadius: isSelected ? 1 : 0,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  filter,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF757575),
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductsList() {
    final products = filteredProducts;

    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.white, Color(0xFFFBFBFB)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.15),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.inventory_outlined,
                size: 64,
                color: Color(0xFF43A047),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No products found',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFilter == 'All'
                  ? 'Add your first product!'
                  : 'Try changing the filter',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF757575),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return _buildProductCard(products[index], index);
      },
    );
  }

  Widget _buildProductCard(Product product, int index) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    Color statusColor;
    switch (product.status) {
      case 'In Stock':
        statusColor = const Color(0xFF4CAF50);
        break;
      case 'Low Stock':
        statusColor = const Color(0xFFFF8F00);
        break;
      case 'Out of Stock':
        statusColor = const Color(0xFFEF5350);
        break;
      default:
        statusColor = const Color(0xFF9E9E9E);
    }

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0xFFFBFBFB)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  AddNewProductScreen(productToEdit: product),
                        ),
                      );

                      // Refresh if product was edited
                      if (result == true) {
                        _refreshProducts();
                      }
                    },
                    child: Padding(
                      padding: EdgeInsets.all(width * 0.04),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product Image
                              Container(
                                width: width * 0.24,
                                height: width * 0.24,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      statusColor.withOpacity(0.15),
                                      statusColor.withOpacity(0.08),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child:
                                      product.image.startsWith('http')
                                          ? Image.network(
                                            product.image,
                                            fit: BoxFit.cover,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stack,
                                            ) {
                                              return Center(
                                                child: Text(
                                                  '📦',
                                                  style: TextStyle(
                                                    fontSize: width * 0.12,
                                                  ),
                                                ),
                                              );
                                            },
                                          )
                                          : Center(
                                            child: Text(
                                              product.image.isNotEmpty
                                                  ? product.image
                                                  : '📦',
                                              style: TextStyle(
                                                fontSize: width * 0.12,
                                              ),
                                            ),
                                          ),
                                ),
                              ),
                              SizedBox(width: width * 0.04),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: GoogleFonts.poppins(
                                        fontSize: width * 0.045,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF4CAF50),
                                        height: 1.3,
                                        letterSpacing: -0.3,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: width * 0.025,
                                        vertical: width * 0.012,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFE3F2FD),
                                            Color(0xFFBBDEFB),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        product.category,
                                        style: GoogleFonts.inter(
                                          fontSize: width * 0.032,
                                          color: const Color(0xFF0D47A1),
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.inventory_2_outlined,
                                          size: width * 0.035,
                                          color: const Color(0xFF757575),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          'Stock: ${product.stock}',
                                          style: GoogleFonts.inter(
                                            fontSize: width * 0.032,
                                            color: const Color(0xFF757575),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: width * 0.04),
                          Container(
                            padding: EdgeInsets.all(width * 0.035),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF5F5F5), Color(0xFFEEEEEE)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: width * 0.035,
                                    vertical: width * 0.02,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF4CAF50),
                                        Color(0xFF66BB6A),
                                        Color(0xFF81C784),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF4CAF50,
                                        ).withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '₹${product.price.toStringAsFixed(0)}',
                                    style: GoogleFonts.poppins(
                                      fontSize: width * 0.042,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: width * 0.03,
                                    vertical: width * 0.02,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors:
                                          product.status == 'In Stock'
                                              ? const [
                                                Color(0xFFE8F5E9),
                                                Color(0xFFC8E6C9),
                                              ]
                                              : product.status == 'Low Stock'
                                              ? const [
                                                Color(0xFFFFF3E0),
                                                Color(0xFFFFE0B2),
                                              ]
                                              : const [
                                                Color(0xFFFFEBEE),
                                                Color(0xFFFFCDD2),
                                              ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: statusColor.withOpacity(0.4),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: statusColor,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: statusColor.withOpacity(
                                                0.6,
                                              ),
                                              blurRadius: 6,
                                              spreadRadius: 1,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        product.status,
                                        style: GoogleFonts.inter(
                                          fontSize: width * 0.032,
                                          fontWeight: FontWeight.w700,
                                          color: statusColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF1565C0),
                                        Color(0xFF1976D2),
                                        Color(0xFF1E88E5),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF1976D2,
                                        ).withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    AddNewProductScreen(
                                                      productToEdit: product,
                                                    ),
                                          ),
                                        );

                                        if (result == true) {
                                          _refreshProducts();
                                        }
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: width * 0.035,
                                          vertical: width * 0.02,
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              'Edit',
                                              style: GoogleFonts.poppins(
                                                color: Colors.white,
                                                fontSize: width * 0.035,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: Colors.white,
                                              size: width * 0.032,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _backgroundController.dispose();
    _headerAnimationController.dispose();
    super.dispose();
  }
}
