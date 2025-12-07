import 'dart:math';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/usernamemodel.dart';
import 'delivery_Address_screen.dart';
import 'order_succ.dart';

class OrderSummaryScreen extends StatefulWidget {
  final String productName;
  final String productImage;
  final double
  totalPrice; // Note: This value is effectively ignored as it's recalculated
  final int quantity;
  final double basePrice;
  final String customerName;
  final String customerMobile;
  final String deliveryAddress;
  final AddressType addressType;
  final String deliveryInstructions;
  final String sellerEmail;
  final String productId; // 🔥 FIX 1: Added productId

  Usernamemodel? usernamemodelObj;

  OrderSummaryScreen({
    super.key,
    required this.productName,
    required this.productImage,
    required this.totalPrice,
    required this.quantity,
    required this.basePrice,
    required this.customerName,
    required this.customerMobile,
    required this.deliveryAddress,
    required this.addressType,
    required this.deliveryInstructions,
    required this.usernamemodelObj,
    required this.sellerEmail,
    required this.productId, // 🔥 FIX 2: Required productId in constructor
  });

  @override
  State<OrderSummaryScreen> createState() =>
      _OrderSummaryScreenState(usernamemodelObj);
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  Usernamemodel? usernamemodelObj;
  _OrderSummaryScreenState(this.usernamemodelObj);
  late Razorpay _razorpay;

  // Calculated properties based on widget data
  double get deliveryCharges => 49.0;
  double get ecoDiscount => 30.0;
  double get subtotal => widget.basePrice * widget.quantity;
  double get grandTotal => subtotal + deliveryCharges - ecoDiscount;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    super.dispose();
    _razorpay.clear();
  }

  // 🔥 NEW/UPDATED: Method to decrement product stock
  // order_summary.dart (in _OrderSummaryScreenState)

  Future<void> _decrementStock() async {
    // 1. productId ची व्हॅल्यू तपासा
    if (widget.productId == null || widget.productId.isEmpty) {
      debugPrint("❌ CRITICAL: Product ID is missing. Cannot decrement stock.");
      return;
    }

    final productRef = FirebaseFirestore.instance
        .collection('products')
        .doc(widget.productId); // हा डॉक्यूमेंट ID आहे

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final docSnapshot = await transaction.get(productRef);
        if (!docSnapshot.exists) {
          throw Exception("Product not found for stock update.");
        }

        // 2. 'productStock' फील्डचे नाव Firebase Console मध्ये तपासा
        final currentStock =
            (docSnapshot.data()?['productStock'] as num?)?.toInt() ?? 0;
        final newStock = currentStock - widget.quantity;

        if (newStock < 0) {
          throw Exception(
            "Stock quantity mismatch. Order size exceeds current stock.",
          );
        }

        // 3. 'productStock' फील्ड अपडेट करा
        transaction.update(productRef, {'productStock': newStock});
      });

      debugPrint(
        "✅ Product stock decremented successfully. New Stock: ${widget.quantity} items less.",
      );
    } catch (e) {
      debugPrint("❌ Failed to decrement stock for ${widget.productId}: $e");
      // जर येथे 'PERMISSION_DENIED' एरर येत असेल, तर Firebase Security Rules तपासा.
    }
  }

  // 🔥 FIX: Saving 'userEmail' instead of 'userId'
  Future<void> _saveOrderToFirebase() async {
    if (usernamemodelObj?.email == null || usernamemodelObj!.email!.isEmpty) {
      debugPrint("❌ Error: User Email is missing. Cannot save order.");
      return;
    }

    final String orderId =
        'ECO-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    final orderData = {
      'orderId': orderId,
      'userEmail': usernamemodelObj!.email, // 🔥 FIX: Saving user's email
      'sellerEmail': widget.sellerEmail,
      'productName': widget.productName,
      'productImage': widget.productImage,
      'totalPrice': grandTotal,
      'quantity': widget.quantity,
      'basePrice': widget.basePrice,
      'customerName': widget.customerName,
      'customerMobile': widget.customerMobile,
      'deliveryAddress': widget.deliveryAddress,
      'addressType': widget.addressType.name,
      'deliveryInstructions': widget.deliveryInstructions,
      'orderStatus': 'In Progress', // Initial status
      'createdAt': FieldValue.serverTimestamp(),
      'productId': widget.productId, // Saving productId for tracking
    };

    try {
      await FirebaseFirestore.instance.collection('orders').add(orderData);
      debugPrint("✅ Order saved successfully to 'orders' collection: $orderId");
    } catch (e) {
      debugPrint('❌ Error saving order: $e');
    }
  }

  void openCheckout() {
    var options = {
      'key': 'rzp_test_1DP5mmOlF5G5ag', // ⚠️ Dummy test key
      'amount': grandTotal * 100, // in paise
      'name': 'EcoTrack AI',
      'description': 'Eco Product Purchase',
      'prefill': {'contact': '9697718585', 'email': 'testuser@gmail.com'},
      'theme': {'color': '#43A047'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // 1. Save the order record
    _saveOrderToFirebase();
    // 2. Decrement the product stock
    _decrementStock();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => OrderSuccessScreen(usernamemodelObj: usernamemodelObj),
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Payment Failed ❌")));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("External Wallet Selected")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF0),
      body: Stack(
        children: [
          const AnimatedBubbleBackground(),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildGlossyCard(child: _buildProductDetailsCard()),
                    const SizedBox(height: 16),
                    _buildGlossyCard(child: _buildDeliveryAddressCard()),
                    const SizedBox(height: 16),
                    _buildGlossyCard(child: _buildPriceBreakdownCard()),
                    const SizedBox(height: 16),

                    _buildProceedButton(),
                    const SizedBox(height: 12),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline, size: 16, color: Colors.grey),
                        SizedBox(width: 4),
                        Text(
                          '100% Secure & Encrypted Payment',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () {
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
          ),
        ),
        const SizedBox(width: 16),
        const Text(
          'Order Summary',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildGlossyCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.8),
            Colors.white.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(16.0), child: child),
    );
  }

  Widget _buildProductDetailsCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Product Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.productImage,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) =>
                        const Icon(Icons.image, size: 80, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.productName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Premium quality organic fertilizer', // Placeholder description
                    style: TextStyle(
                      color: Color.fromARGB(255, 117, 117, 117),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Qty: ${widget.quantity}',
                        style: const TextStyle(
                          color: Color.fromARGB(255, 117, 117, 117),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Compost', // Placeholder category
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Text(
              // Display base price * quantity (subtotal)
              '₹${subtotal.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeliveryAddressCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Delivery Address',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            InkWell(
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement navigation to ChangeAddressScreen
              },
              child: Text(
                'Change',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.location_on_outlined, color: Colors.green.shade700),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.customerName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.addressType.name.toUpperCase(),
                          style: TextStyle(
                            color: Colors.green.shade800,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.deliveryAddress,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.customerMobile,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  if (widget.deliveryInstructions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Instructions: ${widget.deliveryInstructions}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceBreakdownCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Price Breakdown',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _PriceRow(
          label: 'Subtotal (${widget.quantity} items)',
          amount: '₹${subtotal.toStringAsFixed(2)}',
        ),
        _PriceRow(
          label: 'Delivery Charges',
          amount: '₹${deliveryCharges.toStringAsFixed(2)}',
        ),
        _PriceRow(
          label: 'Eco Discount',
          amount: '-₹${ecoDiscount.toStringAsFixed(2)}',
          amountColor: Colors.green,
        ),
        const Divider(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Grand Total',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '₹${grandTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProceedButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [Colors.green.shade500, Colors.green.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Passing all data to the next screen (PaymentScreen)
            openCheckout();
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Proceed to Payment  ₹${grandTotal.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String amount;
  final Color? amountColor;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: amountColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// Animated Background Classes (No functional changes)
// ------------------------------------------------------------------

class AnimatedBubbleBackground extends StatefulWidget {
  const AnimatedBubbleBackground({super.key});

  @override
  State<AnimatedBubbleBackground> createState() =>
      _AnimatedBubbleBackgroundState();
}

class _AnimatedBubbleBackgroundState extends State<AnimatedBubbleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Bubble> bubbles = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();

    for (int i = 0; i < 20; i++) {
      bubbles.add(Bubble(random));
    }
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
        return CustomPaint(
          size: Size.infinite,
          painter: BubblePainter(bubbles, _controller.value),
        );
      },
    );
  }
}

class Bubble {
  final double x;
  double y;
  final double radius;
  final Color color;
  final double speed;
  final Random random;

  Bubble(this.random)
    : x = random.nextDouble(),
      y = random.nextDouble(),
      radius = random.nextDouble() * 10 + 5,
      color = Colors.green.withOpacity(random.nextDouble() * 0.2 + 0.05),
      speed = random.nextDouble() * 0.005 + 0.001;

  void move() {
    y -= speed;
    if (y < -0.1) y = 1.1;
  }
}

class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  final double animationValue;

  BubblePainter(this.bubbles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (var bubble in bubbles) {
      bubble.move();
      final paint = Paint()..color = bubble.color;
      canvas.drawCircle(
        Offset(bubble.x * size.width, bubble.y * size.height),
        bubble.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
