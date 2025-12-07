import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../model/product_model.dart';

class AlertsScreen extends StatefulWidget {
  final List<Product> lowStockProducts;
  final Product? highlightedProduct;

  const AlertsScreen({
    Key? key,
    required this.lowStockProducts,
    this.highlightedProduct,
  }) : super(key: key);

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _backgroundController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  bool _isTitleVisible = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() {
          _isTitleVisible = true;
        });
        _animationController.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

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
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              );
            },
          ),

          // Floating Warning Orbs
          ...List.generate(10, (index) {
            return AnimatedBuilder(
              animation: _backgroundController,
              builder: (context, child) {
                final t = _backgroundController.value;
                final speed = 0.3 + (index * 0.12);
                final phase = index * 0.628;

                final offsetX = math.sin((t * speed + phase) * 2 * math.pi);
                final offsetY = math.cos(
                  (t * speed * 0.8 + phase * 1.4) * 2 * math.pi,
                );

                final x = size.width * (0.5 + offsetX * 0.45);
                final y = size.height * (0.5 + offsetY * 0.45);

                final orbSize = 60.0 + (index * 20.0);
                final opacity = (0.02 +
                        (0.03 * math.sin((t * 3 + index) * math.pi)))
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
                              const Color(0xFFFF8F00).withOpacity(0.5),
                              const Color(0xFFFF8F00).withOpacity(0.2),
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
            child: Column(
              children: [
                // Premium Header
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  padding: EdgeInsets.fromLTRB(
                    width * 0.05,
                    width * 0.02,
                    width * 0.05,
                    width * 0.03,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(-1.0, -1.0),
                      end: Alignment(1.0, 1.0),
                      colors: [
                        Color(0xFFFF6F00),
                        Color(0xFFFF8F00),
                        Color(0xFFFFA726),
                        Color(0xFFFFB74D),
                      ],
                      stops: [0.0, 0.3, 0.7, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8F00).withOpacity(0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: AnimatedOpacity(
                    opacity: _isTitleVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeInOut,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Icon(
                            Icons.arrow_back,
                            size: width * 0.08,
                            color: Colors.white,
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
                                    "Stock Alerts",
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
                                      '⚠️',
                                      style: TextStyle(fontSize: width * 0.04),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${widget.lowStockProducts.length} items need attention",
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
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            Icons.warning_rounded,
                            color: Colors.white,
                            size: width * 0.065,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Content
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: AnimatedBuilder(
                      animation: _slideAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _slideAnimation.value),
                          child:
                              widget.lowStockProducts.isEmpty
                                  ? _buildEmptyState(width)
                                  : _buildAlertsList(width),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(double width) {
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
                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              size: width * 0.18,
              color: const Color(0xFF4CAF50),
            ),
          ),
          SizedBox(height: width * 0.06),
          Text(
            'All Good! 🎉',
            style: GoogleFonts.poppins(
              fontSize: width * 0.06,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF4CAF50),
            ),
          ),
          SizedBox(height: width * 0.02),
          Text(
            'No low stock alerts currently',
            style: GoogleFonts.inter(
              fontSize: width * 0.04,
              color: const Color(0xFF757575),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsList(double width) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        width * 0.045,
        width * 0.05,
        width * 0.045,
        width * 0.05,
      ),
      physics: const BouncingScrollPhysics(),
      children: [
        if (widget.highlightedProduct != null) ...[
          _buildHighlightedCard(widget.highlightedProduct!, width),
          SizedBox(height: width * 0.06),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: width * 0.025,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFFF8F00).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.list_rounded,
                  color: const Color(0xFFFF8F00),
                  size: width * 0.05,
                ),
                SizedBox(width: width * 0.025),
                Text(
                  'All Low Stock Items',
                  style: GoogleFonts.poppins(
                    fontSize: width * 0.04,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF8F00),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: width * 0.04),
        ],
        ...widget.lowStockProducts.asMap().entries.map((entry) {
          final index = entry.key;
          final product = entry.value;
          if (product.name != widget.highlightedProduct?.name) {
            return Padding(
              padding: EdgeInsets.only(bottom: width * 0.04),
              child: _buildAlertProductCard(product, width, index),
            );
          }
          return const SizedBox.shrink();
        }).toList(),
      ],
    );
  }

  Widget _buildHighlightedCard(Product product, double width) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            padding: EdgeInsets.all(width * 0.04),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFEBEE), Color(0xFFFFCDD2)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFEF5350), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF5350).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEF5350), Color(0xFFE53935)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF5350).withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.priority_high_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'URGENT ACTION REQUIRED',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFFEF5350),
                              fontWeight: FontWeight.w800,
                              fontSize: width * 0.038,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'Item tapped from dashboard',
                            style: GoogleFonts.inter(
                              color: const Color(0xFFEF5350).withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                              fontSize: width * 0.032,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFEF5350).withOpacity(0.0),
                          const Color(0xFFEF5350).withOpacity(0.5),
                          const Color(0xFFEF5350).withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildAlertProductCard(product, width, 0, isHighlighted: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAlertProductCard(
    Product product,
    double width,
    int index, {
    bool isHighlighted = false,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 120)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              decoration: BoxDecoration(
                gradient:
                    isHighlighted
                        ? const LinearGradient(
                          colors: [Colors.white, Color(0xFFFFF5F5)],
                        )
                        : const LinearGradient(
                          colors: [Colors.white, Color(0xFFFBFBFB)],
                        ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8F00).withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {},
                  child: Padding(
                    padding: EdgeInsets.all(width * 0.04),
                    child: Row(
                      children: [
                        Container(
                          width: width * 0.2,
                          height: width * 0.2,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFFF8F00).withOpacity(0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              product.image,
                              style: TextStyle(fontSize: width * 0.1),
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
                                  fontSize: width * 0.042,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF212121),
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: width * 0.015),
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: width * 0.025,
                                      vertical: width * 0.012,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFFEBEE),
                                          Color(0xFFFFCDD2),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(
                                          0xFFEF5350,
                                        ).withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.inventory_2_outlined,
                                          size: width * 0.035,
                                          color: const Color(0xFFEF5350),
                                        ),
                                        SizedBox(width: width * 0.015),
                                        Text(
                                          '${product.stock} left',
                                          style: GoogleFonts.inter(
                                            fontSize: width * 0.032,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFFEF5350),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: width * 0.02),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: width * 0.025,
                                      vertical: width * 0.012,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFE8F5E9),
                                          Color(0xFFC8E6C9),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '₹${product.price.toStringAsFixed(0)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: width * 0.032,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF4CAF50),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF8F00), Color(0xFFFFA726)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF8F00).withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: width * 0.04,
                            color: Colors.white,
                          ),
                        ),
                      ],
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
    super.dispose();
  }
}
