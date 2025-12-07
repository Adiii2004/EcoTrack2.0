// lib/screens/seller_dashboard_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';

import '../model/product_model.dart' hide Usernamemodel;
import '../model/usernamemodel.dart';
import '../controller/seller_dashboard_controller.dart'; // Import the controller
import 'addnewproduct_screen.dart';
import 'my_all_products_screen.dart';
import 'order_screen.dart';
import 'alerts_screen.dart';

class SellerDashboard extends StatefulWidget {
  final Usernamemodel? usernamemodelObj;
  const SellerDashboard({super.key, required this.usernamemodelObj});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard>
    with TickerProviderStateMixin {
  late SellerDashboardController _controller; // Controller instance
  int _selectedIndex = 0;
  // ... other animation controllers ...
  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late AnimationController _particleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Initialize the controller and pass the required object
    _controller = SellerDashboardController(
      usernamemodelObj: widget.usernamemodelObj,
    );

    // Initial call to fetch data is now inside the controller's constructor
    // _fetchSellerProducts(); // Removed

    // Main content animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Background gradient animation - continuous
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();

    // Particle animation - continuous
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();
  }

  // Removed _fetchSellerProducts() as it is now in the controller

  @override
  Widget build(BuildContext context) {
    // Wrap the entire view with ChangeNotifierProvider
    return ChangeNotifierProvider<SellerDashboardController>.value(
      value: _controller,
      child: Consumer<SellerDashboardController>(
        builder: (context, controller, child) {
          final size = MediaQuery.of(context).size;

          return Scaffold(
            body: Stack(
              children: [
                // Animated Backgrounds (kept same for brevity)
                _buildAnimatedBackground(size),

                // Main Content
                SafeArea(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: AnimatedBuilder(
                      animation: _slideAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _slideAnimation.value),
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Column(
                              children: [
                                _buildHeader(
                                  controller.data.lowStockProducts,
                                ), // Passed low stock for badge
                                Expanded(
                                  child: SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Use controller's state here
                                        controller.isLoading
                                            ? _buildLoadingIndicator() // Added loading indicator
                                            : _buildOverviewSection(
                                              controller.data,
                                            ),
                                        const SizedBox(height: 24),
                                        _buildManageProductsCard(),
                                        const SizedBox(height: 20),
                                        _buildViewAllProductsCard(),
                                        const SizedBox(height: 20),
                                        _buildOrdersEarningsCard(),
                                        const SizedBox(height: 24),
                                        _buildRecentOrdersSection(),
                                        const SizedBox(height: 20),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: _buildBottomNav(
              controller.data.lowStockProducts,
            ), // Passed low stock for badge
          );
        },
      ),
    );
  }

  // --- UI Builder Methods ---

  Widget _buildAnimatedBackground(Size size) {
    // This part remains mostly the same, using the AnimationControllers
    return Stack(
      children: [
        // HD Animated Gradient Background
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
                      const Color(0xFFFFFBEA),
                      const Color(0xFFFFF4E0),
                      math.sin(t * math.pi) * 0.5 + 0.5,
                    )!,
                    Color.lerp(
                      const Color(0xFFFFF8DC),
                      const Color(0xFFFFEFCE),
                      math.cos(t * math.pi * 1.3) * 0.5 + 0.5,
                    )!,
                    Color.lerp(
                      const Color(0xFFFFEECC),
                      const Color(0xFFFFE8BA),
                      math.sin(t * math.pi * 0.7) * 0.5 + 0.5,
                    )!,
                    Color.lerp(
                      const Color(0xFFFFF5E1),
                      const Color(0xFFFFFBEA),
                      math.cos(t * math.pi * 1.7) * 0.5 + 0.5,
                    )!,
                  ],
                  stops: const [0.0, 0.33, 0.66, 1.0],
                ),
              ),
            );
          },
        ),

        // Large Floating Orbs
        ...List.generate(20, (index) {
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

              final orbSize = 80.0 + (index * 30.0);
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
                            (index % 3 == 0
                                    ? const Color(0xFF66BB6A)
                                    : index % 3 == 1
                                    ? const Color(0xFF81C784)
                                    : const Color(0xFF4CAF50))
                                .withOpacity(0.5),
                            (index % 3 == 0
                                    ? const Color(0xFF66BB6A)
                                    : index % 3 == 1
                                    ? const Color(0xFF81C784)
                                    : const Color(0xFF4CAF50))
                                .withOpacity(0.2),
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

        // Small Floating Particles
        ...List.generate(50, (index) {
          return AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) {
              final t = _particleController.value;
              final speed = 0.15 + (index * 0.05);
              final phase = index * 0.251;

              final x = size.width * ((t * speed + phase) % 1.0);
              final y =
                  size.height * ((t * speed * 1.3 + phase * 0.7) % 1.0) +
                  math.sin((t * speed * 4 + phase) * 2 * math.pi) * 30;

              final particleSize = 9.0 + (index % 4);
              final opacity = (0.15 +
                      (0.15 * math.sin((t * 2 + index * 0.3) * math.pi)))
                  .clamp(0.0, 1.0);

              return Positioned(
                left: x,
                top: y,
                child: IgnorePointer(
                  child: Container(
                    width: particleSize,
                    height: particleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF66BB6A).withOpacity(opacity * 0.6),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF66BB6A,
                          ).withOpacity(opacity * 0.5),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }),

        // Shimmer Effect Overlay
        AnimatedBuilder(
          animation: _backgroundController,
          builder: (context, child) {
            final t = _backgroundController.value;
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1.0 + t * 3, -1.0),
                  end: Alignment(1.0 + t * 3, 1.0),
                  colors: [
                    Colors.white.withOpacity(0.0),
                    Colors.white.withOpacity(0.03),
                    Colors.white.withOpacity(0.0),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // Modified to take lowStockProducts for notification badge
  Widget _buildHeader(List<Product> lowStockProducts) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 24),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'EcoTrack AI',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2E7D32),
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.notifications_outlined, size: 22),
              ),
              if (lowStockProducts.isNotEmpty) // Use controller data
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF5350),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF43A047).withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      heightFactor: 5,
      child: Column(
        children: [
          CircularProgressIndicator(color: const Color(0xFF43A047)),
          const SizedBox(height: 12),
          Text(
            'Fetching data...',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF757575),
            ),
          ),
        ],
      ),
    );
  }

  // Modified to take SellerDashboardData
  Widget _buildOverviewSection(SellerDashboardData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Seller Overview',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF212121),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Products',
                '${data.totalProducts}', // Used controller data
                Icons.inventory_2_outlined,
                const Color(0xFF2196F3),
                [const Color(0xFF1976D2), const Color(0xFF42A5F5)],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildStatCard(
                'Active Orders',
                '${data.activeOrdersCount}', // Used controller data
                Icons.shopping_bag_outlined,
                const Color(0xFFFF9800),
                [const Color(0xFFF57C00), const Color(0xFFFFB74D)],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Earnings',
                '₹${data.totalEarnings.toStringAsFixed(0)}', // Used controller data
                Icons.account_balance_wallet_outlined,
                const Color(0xFF4CAF50),
                [const Color(0xFF388E3C), const Color(0xFF66BB6A)],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildStatCard(
                'Low Stock',
                '${data.lowStockCount}', // Used controller data
                Icons.warning_amber_outlined,
                const Color(0xFFEF5350),
                [const Color(0xFFE53935), const Color(0xFFEF5350)],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    List<Color> gradient,
  ) {
    // ... (rest of _buildStatCard remains the same)
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, animValue, child) {
        final safeOpacity = animValue.clamp(0.0, 1.0);

        return Transform.scale(
          scale: 0.85 + (0.15 * animValue),
          child: Opacity(
            opacity: safeOpacity,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: gradient,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: gradient[0].withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF757575),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF212121),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ... (rest of the build methods remain the same)

  Widget _buildManageProductsCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Manage Your Products',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF212121),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddNewProductScreen(),
              ),
            );
            // Refresh data after potentially adding a new product
            // Call the fetch function on the controller instance
            Provider.of<SellerDashboardController>(
              context,
              listen: false,
            ).startListeningForProducts();
          },
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF66BB6A), Color(0xFF81C784)],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF66BB6A).withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add New Product',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'List compost or eco items',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.95),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildViewAllProductsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF2196F3).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2196F3).withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MyProductsScreen()),
          );
          // Refresh data after potentially updating a product
          Provider.of<SellerDashboardController>(
            context,
            listen: false,
          ).startListeningForProducts();
        },
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.inventory_outlined,
                color: Color(0xFF2196F3),
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'View All Products',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF212121),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your listings',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF2196F3),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersEarningsCard() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OrderScreen()),
        );
        // Refresh data after potentially fulfilling an order
        Provider.of<SellerDashboardController>(
          context,
          listen: false,
        ).startListeningForProducts();
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFF9800).withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF9800).withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFF9800).withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.trending_up,
                color: Color(0xFFFF9800),
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Orders & Earnings',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF212121),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track your sales',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFFFF9800),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrdersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF212121),
                letterSpacing: 0.3,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => OrderScreen()),
                );
              },
              child: Text(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF43A047),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildActivityItem(
          'New Order Received',
          'Organic Compost - ₹150',
          Icons.shopping_bag,
          const Color(0xFF4CAF50),
          '2 hours ago',
        ),
        const SizedBox(height: 12),
        _buildActivityItem(
          'Low Stock Alert',
          'Bio Fertilizer - Only 3 left',
          Icons.warning_amber,
          const Color(0xFFFF9800),
          '5 hours ago',
        ),
        const SizedBox(height: 12),
        _buildActivityItem(
          'Product Sold',
          'Bamboo Toothbrush - ₹199',
          Icons.check_circle,
          const Color(0xFF2196F3),
          'Yesterday',
        ),
      ],
    );
  }

  Widget _buildActivityItem(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    String time,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF212121),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF9E9E9E),
            ),
          ),
        ],
      ),
    );
  }

  // Modified to take lowStockProducts for badge in nav item
  Widget _buildBottomNav(List<Product> lowStockProducts) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, -10),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: const Color(0xFF4CAF50).withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                Icons.home_rounded,
                'Dashboard',
                0,
                false,
                lowStockProducts,
              ),
              _buildNavItem(
                Icons.inventory_2_rounded,
                'Products',
                1,
                false,
                lowStockProducts,
              ),
              _buildNavItem(
                Icons.shopping_bag_rounded,
                'Orders',
                2,
                false,
                lowStockProducts,
              ),
              _buildNavItem(
                Icons.notifications_rounded,
                'Alerts',
                3,
                lowStockProducts.isNotEmpty,
                lowStockProducts,
              ), // Low stock alert badge
              _buildNavItem(
                Icons.person_rounded,
                'Profile',
                4,
                false,
                lowStockProducts,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Modified _buildNavItem signature
  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    bool showBadge,
    List<Product> lowStockProducts,
  ) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () async {
        setState(() {
          _selectedIndex = index;
        });

        // Navigate based on selection
        switch (index) {
          case 0:
            // Already on Dashboard
            break;
          case 1:
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MyProductsScreen()),
            );
            Provider.of<SellerDashboardController>(
              context,
              listen: false,
            ).startListeningForProducts();
            break;
          case 2:
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => OrderScreen()),
            );
            Provider.of<SellerDashboardController>(
              context,
              listen: false,
            ).startListeningForProducts();
            break;
          case 3:
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => AlertsScreen(
                      lowStockProducts: lowStockProducts, // Use controller data
                      highlightedProduct: null,
                    ),
              ),
            );
            Provider.of<SellerDashboardController>(
              context,
              listen: false,
            ).startListeningForProducts();
            break;
          case 4:
            // Profile screen - coming soon
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Profile screen coming soon!',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
                backgroundColor: const Color(0xFF43A047),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            break;
        }
      },
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 300),
        tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12 + (value * 4),
              vertical: 8,
            ),
            decoration: BoxDecoration(
              gradient:
                  isSelected
                      ? LinearGradient(
                        colors: [
                          const Color(0xFF4CAF50).withOpacity(0.15),
                          const Color(0xFF66BB6A).withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                      : null,
              borderRadius: BorderRadius.circular(16),
              border:
                  isSelected
                      ? Border.all(
                        color: const Color(0xFF4CAF50).withOpacity(0.2),
                        width: 1,
                      )
                      : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Animated background circle
                    if (isSelected)
                      Positioned.fill(
                        child: Transform.scale(
                          scale: value,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFF4CAF50).withOpacity(0.15),
                                  const Color(0xFF4CAF50).withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Icon
                    Transform.scale(
                      scale: 1.0 + (value * 0.15),
                      child: Icon(
                        icon,
                        color: Color.lerp(
                          const Color(0xFF9E9E9E),
                          const Color(0xFF43A047),
                          value,
                        ),
                        size: 26,
                      ),
                    ),
                    // Notification badge
                    if (showBadge && index == 3) // Use showBadge property
                      Positioned(
                        right: -2,
                        top: -2,
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 600),
                          tween: Tween(begin: 0.0, end: 1.0),
                          curve: Curves.elasticOut,
                          builder: (context, badgeValue, child) {
                            return Transform.scale(
                              scale: badgeValue,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFEF5350),
                                      Color(0xFFE53935),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFEF5350,
                                      ).withOpacity(0.5),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4 + (value * 2)),
                // Animated label
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  style: GoogleFonts.inter(
                    fontSize: 10 + (value * 1),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color:
                        Color.lerp(
                          const Color(0xFF9E9E9E),
                          const Color(0xFF43A047),
                          value,
                        )!,
                    letterSpacing: 0.3,
                  ),
                  child: Text(label),
                ),
                // Animated indicator dot
                SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: isSelected ? 20 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    gradient:
                        isSelected
                            ? const LinearGradient(
                              colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                            )
                            : null,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow:
                        isSelected
                            ? [
                              BoxShadow(
                                color: const Color(0xFF4CAF50).withOpacity(0.5),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                            : [],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _backgroundController.dispose();
    _particleController.dispose();
    _controller.dispose(); // Dispose the controller
    super.dispose();
  }
}
