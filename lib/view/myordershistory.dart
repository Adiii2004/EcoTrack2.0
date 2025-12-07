import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/usernamemodel.dart';

// 🔥 Order Model Class (No change needed here as it reads fields)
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
    }

    return OrderModel(
      orderId: data?['orderId'] ?? doc.id.substring(0, 8),
      productName: data?['productName'] ?? 'Unknown Product',
      price: price,
      orderDate: dateString,
      status: status,
      imageUrl: data?['productImage'] ?? 'https://via.placeholder.com/150',
    );
  }
}

class MyOrdersHistoryScreen extends StatefulWidget {
  final Usernamemodel? usernamemodelObj; // 🔥 MODIFIED: Accept Usernamemodel

  const MyOrdersHistoryScreen({super.key, required this.usernamemodelObj});

  @override
  _OrderScreenState createState() => _OrderScreenState();
}

class _OrderScreenState extends State<MyOrdersHistoryScreen> {
  int _selectedIndex = 0;
  bool _isTitleVisible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() {
          _isTitleVisible = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    // 🔥 FIX: Extract email for querying
    final String? userEmail = widget.usernamemodelObj?.email;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8F5E9), Color(0xFFF1F8F4), Color(0xFFFAFBFC)],
          ),
        ),
        child: SafeArea(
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
                      Color(0xFF4CAF50),
                      Color(0xFF66BB6A),
                      Color(0xFF81C784),
                      Color(0xFFA5D6A7),
                    ],
                    stops: [0.0, 0.3, 0.7, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withOpacity(0.4),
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
                            Text(
                              "My Eco Orders",
                              style: TextStyle(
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
                            const SizedBox(height: 4),
                            Text(
                              "Track Your Sustainable Journey",
                              style: TextStyle(
                                fontSize: width * 0.035,
                                color: Colors.white.withOpacity(0.95),
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: width * 0.05),
              // Enhanced Tab Section
              Container(
                margin: EdgeInsets.symmetric(horizontal: width * 0.045),
                padding: EdgeInsets.all(width * 0.015),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2E7D32).withOpacity(0.1),
                      blurRadius: 25,
                      offset: const Offset(0, 8),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        "All Orders",
                        0,
                        width,
                        Icons.grid_view_rounded,
                      ),
                    ),
                    SizedBox(width: width * 0.015),
                    Expanded(
                      child: _buildTabButton(
                        "In Progress",
                        1,
                        width,
                        Icons.pending_actions_rounded,
                      ),
                    ),
                    SizedBox(width: width * 0.015),
                    Expanded(
                      child: _buildTabButton(
                        "Delivered",
                        2,
                        width,
                        Icons.verified_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: width * 0.05),
              // Orders List
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    width * 0.045,
                    0,
                    width * 0.045,
                    width * 0.05,
                  ),
                  physics: const BouncingScrollPhysics(),
                  child:
                      _selectedIndex == 0
                          ? OrderList(
                            type: "All Orders",
                            width: width,
                            userEmail: userEmail,
                          ) // 🔥 FIX: Pass userEmail
                          : _selectedIndex == 1
                          ? OrderList(
                            type: "In Progress",
                            width: width,
                            userEmail: userEmail,
                          ) // 🔥 FIX: Pass userEmail
                          : OrderList(
                            type: "Delivered",
                            width: width,
                            userEmail: userEmail,
                          ), // 🔥 FIX: Pass userEmail
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, int index, double width, IconData icon) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: width * 0.032),
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? const LinearGradient(
                    colors: [
                      Color(0xFF4CAF50),
                      Color(0xFF66BB6A),
                      Color(0xFF81C784),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withOpacity(0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                      spreadRadius: 0,
                    ),
                  ]
                  : [],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: width * 0.055,
              color: isSelected ? Colors.white : const Color(0xFF757575),
            ),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF757575),
                  fontSize: width * 0.03,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderList extends StatelessWidget {
  final String type;
  final double width;
  final String? userEmail; // 🔥 FIX: Changed from userId to userEmail

  OrderList({
    super.key,
    required this.type,
    required this.width,
    required this.userEmail,
  });

  // 🔥 FIX: Querying by 'userEmail' field instead of 'userId'
  Future<List<OrderModel>> _fetchOrders() async {
    if (userEmail == null || userEmail!.isEmpty) {
      debugPrint('Skipping fetch: User Email is null or empty.');
      return [];
    }

    debugPrint('Fetching orders for User Email: $userEmail, Filter: $type');

    Query query = FirebaseFirestore.instance
        .collection('orders')
        .where(
          'userEmail',
          isEqualTo: userEmail,
        ) // 🔥 FIX: Filter by userEmail field
        .orderBy('createdAt', descending: true); // Sort by latest first

    if (type == "In Progress") {
      query = query.where('orderStatus', isEqualTo: 'In Progress');
    } else if (type == "Delivered") {
      query = query.where('orderStatus', isEqualTo: 'Delivered');
    }

    try {
      final snapshot = await query.get();
      debugPrint('Fetched ${snapshot.docs.length} orders from Firebase.');
      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('❌ Error during Firebase query: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    // MODIFIED: Use FutureBuilder to fetch and display orders
    return FutureBuilder<List<OrderModel>>(
      future: _fetchOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 80.0),
              child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
            ),
          );
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error loading orders: ${snapshot.error}'));
        }

        final filteredOrders = snapshot.data ?? [];

        if (filteredOrders.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(top: width * 0.1),
            child: Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: width * 0.2,
                  color: const Color(0xFFC8E6C9),
                ),
                const SizedBox(height: 16),
                Text(
                  'No ${type} found.',
                  style: TextStyle(
                    color: const Color(0xFF757575),
                    fontSize: width * 0.045,
                  ),
                ),
                if (userEmail == null || userEmail!.isEmpty)
                  const Text(
                    'User Email not available. Cannot fetch orders.',
                    style: TextStyle(color: Colors.red),
                  ),
              ],
            ),
          );
        }

        return Column(
          children: List.generate(filteredOrders.length, (index) {
            final order = filteredOrders[index];
            return Padding(
              padding: EdgeInsets.only(bottom: width * 0.04),
              child: OrderItem(
                productName: order.productName,
                orderNumber: order.orderId,
                price: order.price,
                orderDate: order.orderDate,
                status: order.status,
                statusColor:
                    order.status == 'Delivered'
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFFFF8F00),
                imageUrl: order.imageUrl,
                width: width,
                index: index,
              ),
            );
          }),
        );
      },
    );
  }
}

class OrderItem extends StatefulWidget {
  final String productName;
  final String orderNumber;
  final double price;
  final String orderDate;
  final String status;
  final Color statusColor;
  final String imageUrl;
  final double width;
  final int index;

  OrderItem({
    super.key,
    required this.productName,
    required this.orderNumber,
    required this.price,
    required this.orderDate,
    required this.status,
    required this.statusColor,
    required this.imageUrl,
    required this.width,
    required this.index,
  });

  @override
  _OrderItemState createState() => _OrderItemState();
}

class _OrderItemState extends State<OrderItem> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _scaleAnimation = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Future.delayed(Duration(milliseconds: widget.index * 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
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
                  onTap: () {},
                  child: Padding(
                    padding: EdgeInsets.all(widget.width * 0.04),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: widget.width * 0.24,
                              height: widget.width * 0.24,
                              decoration: BoxDecoration(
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
                                child: Image.network(
                                  widget.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stack) {
                                    return Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFFE8F5E9),
                                            Color(0xFFC8E6C9),
                                          ],
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.eco_outlined,
                                        size: widget.width * 0.12,
                                        color: const Color(0xFF4CAF50),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            SizedBox(width: widget.width * 0.04),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.productName,
                                    style: TextStyle(
                                      fontSize: widget.width * 0.045,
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
                                      horizontal: widget.width * 0.025,
                                      vertical: widget.width * 0.012,
                                    ),
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFE3F2FD),
                                          Color(0xFFBBDEFB),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      widget.orderNumber,
                                      style: TextStyle(
                                        fontSize: widget.width * 0.032,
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
                                        Icons.calendar_today_rounded,
                                        size: widget.width * 0.035,
                                        color: const Color(0xFF757575),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        widget.orderDate,
                                        style: TextStyle(
                                          fontSize: widget.width * 0.032,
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
                        SizedBox(height: widget.width * 0.04),
                        Container(
                          padding: EdgeInsets.all(widget.width * 0.035),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFF5F5F5), Color(0xFFEEEEEE)],
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: widget.width * 0.035,
                                  vertical: widget.width * 0.02,
                                ),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF4CAF50),
                                      Color(0xFF66BB6A),
                                      Color(0xFF81C784),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF4CAF50),
                                      blurRadius: 8,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  "\$${widget.price.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: widget.width * 0.042,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: widget.width * 0.03,
                                  vertical: widget.width * 0.02,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors:
                                        widget.status == "Delivered"
                                            ? const [
                                              Color(0xFFE8F5E9),
                                              Color(0xFFC8E6C9),
                                            ]
                                            : const [
                                              Color(0xFFFFF3E0),
                                              Color(0xFFFFE0B2),
                                            ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: widget.statusColor.withOpacity(0.4),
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
                                        color: widget.statusColor,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: widget.statusColor
                                                .withOpacity(0.6),
                                            blurRadius: 6,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      widget.status,
                                      style: TextStyle(
                                        fontSize: widget.width * 0.032,
                                        fontWeight: FontWeight.w700,
                                        color: widget.statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF1565C0),
                                      Color(0xFF1976D2),
                                      Color(0xFF1E88E5),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF1976D2),
                                      blurRadius: 8,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {},
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: widget.width * 0.035,
                                        vertical: widget.width * 0.02,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            "Details",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: widget.width * 0.035,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            color: Colors.white,
                                            size: widget.width * 0.032,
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
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
