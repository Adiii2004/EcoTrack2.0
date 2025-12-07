import 'package:flutter/material.dart';


class OrderScreen extends StatefulWidget {
  @override
  _OrderScreenState createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int _selectedIndex = 0;
  bool _isTitleVisible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 200), () {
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

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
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
                duration: Duration(milliseconds: 600),
                padding: EdgeInsets.fromLTRB(
                  width * 0.05,
                  width * 0.02,
                  width * 0.05,
                  width * 0.03,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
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
                      color: Color(0xFF4CAF50).withOpacity(0.4),
                      blurRadius: 30,
                      offset: Offset(0, 12),
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: AnimatedOpacity(
                  opacity: _isTitleVisible ? 1.0 : 0.0,
                  duration: Duration(milliseconds: 800),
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
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 4),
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
                      color: Color(0xFF2E7D32).withOpacity(0.1),
                      blurRadius: 25,
                      offset: Offset(0, 8),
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
                  physics: BouncingScrollPhysics(),
                  child:
                      _selectedIndex == 0
                          ? OrderList(type: "All Orders", width: width)
                          : _selectedIndex == 1
                          ? OrderList(type: "In Progress", width: width)
                          : OrderList(type: "Delivered", width: width),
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
                  ? LinearGradient(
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
                      color: Color(0xFF4CAF50).withOpacity(0.5),
                      blurRadius: 10,
                      offset: Offset(0, 3),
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
              color: isSelected ? Colors.white : Color(0xFF757575),
            ),
            SizedBox(height: 4),
            FittedBox(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Color(0xFF757575),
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

  OrderList({required this.type, required this.width});

  @override
  Widget build(BuildContext context) {
    final orders = [
      {
        'name': 'Bamboo Water Bottle',
        'number': '#ORD-2025-001',
        'price': 24.99,
        'date': 'Oct 3, 2025',
        'status': 'Delivered',
        'image':
            'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=400&h=400&fit=crop',
      },
      {
        'name': 'Organic Cotton Tote Bag',
        'number': '#ORD-2025-002',
        'price': 18.50,
        'date': 'Oct 5, 2025',
        'status': 'In Progress',
        'image':
            'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=400&h=400&fit=crop',
      },
      {
        'name': 'Solar Phone Charger',
        'number': '#ORD-2025-003',
        'price': 45.00,
        'date': 'Oct 1, 2025',
        'status': 'Delivered',
        'image':
            'https://images.unsplash.com/photo-1593642532744-d377ab507dc8?w=400&h=400&fit=crop',
      },
    ];

    List<Map<String, dynamic>> filteredOrders;
    if (type == "In Progress") {
      filteredOrders =
          orders.where((o) => o['status'] == 'In Progress').toList();
    } else if (type == "Delivered") {
      filteredOrders = orders.where((o) => o['status'] == 'Delivered').toList();
    } else {
      filteredOrders = orders;
    }

    return Column(
      children: List.generate(filteredOrders.length, (index) {
        final order = filteredOrders[index];
        return Padding(
          padding: EdgeInsets.only(bottom: width * 0.04),
          child: OrderItem(
            productName: order['name'] as String,
            orderNumber: order['number'] as String,
            price: order['price'] as double,
            orderDate: order['date'] as String,
            status: order['status'] as String,
            statusColor:
                order['status'] == 'Delivered'
                    ? Color(0xFF4CAF50)
                    : Color(0xFFFF8F00),
            imageUrl: order['image'] as String,
            width: width,
            index: index,
          ),
        );
      }),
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
      duration: Duration(milliseconds: 700),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.4),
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
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Color(0xFFFBFBFB)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF4CAF50).withOpacity(0.08),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: Offset(0, 4),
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
                                    offset: Offset(0, 4),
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
                                      decoration: BoxDecoration(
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
                                        color: Color(0xFF4CAF50),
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
                                      color: Color(0xFF4CAF50),
                                      height: 1.3,
                                      letterSpacing: -0.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 8),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: widget.width * 0.025,
                                      vertical: widget.width * 0.012,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFE3F2FD),
                                          Color(0xFFBBDEFB),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      widget.orderNumber,
                                      style: TextStyle(
                                        fontSize: widget.width * 0.032,
                                        color: Color(0xFF0D47A1),
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_rounded,
                                        size: widget.width * 0.035,
                                        color: Color(0xFF757575),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        widget.orderDate,
                                        style: TextStyle(
                                          fontSize: widget.width * 0.032,
                                          color: Color(0xFF757575),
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
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFF5F5F5), Color(0xFFEEEEEE)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: widget.width * 0.035,
                                  vertical: widget.width * 0.02,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF4CAF50),
                                      Color(0xFF66BB6A),
                                      Color(0xFF81C784),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF4CAF50).withOpacity(0.4),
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
                                            ? [
                                              Color(0xFFE8F5E9),
                                              Color(0xFFC8E6C9),
                                            ]
                                            : [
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
                                    SizedBox(width: 6),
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
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF1565C0),
                                      Color(0xFF1976D2),
                                      Color(0xFF1E88E5),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF1976D2).withOpacity(0.4),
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
                                          SizedBox(width: 4),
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
