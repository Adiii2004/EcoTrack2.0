import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../controller/workerprofilecontroller.dart';
import '../model/workermodel.dart';
import 'worker_dashboard.dart';
import 'worker_edit_profile.dart';

class WorkerProfileScreen extends StatefulWidget {
  // Now accepts WorkerModel
  final WorkerModel initialWorker;

  const WorkerProfileScreen({super.key, required this.initialWorker});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen>
    with TickerProviderStateMixin {
  final WorkerProfileController _controller = WorkerProfileController();
  late bool _isAccountActive;

  late AnimationController _scaleController;
  late AnimationController _bubbleController;
  bool isActive = true;
  final List<Bubble> bubbles = [];

  late WorkerModel _currentWorker; // State variable to hold the worker data

  @override
  void initState() {
    super.initState();

    // Initialize state with the model passed in the constructor
    _isAccountActive = widget.initialWorker.isAccountActive;
    _currentWorker = widget.initialWorker;

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    for (int i = 0; i < 20; i++) {
      bubbles.add(Bubble.random());
    }
  }

  Future<void> _toggleAccountActive(bool newValue) async {
    if (_isAccountActive == newValue) return;

    setState(() {
      _isAccountActive = newValue;
    });

    try {
      // Direct call to Firestore to update the specific field
      await _controller.updateAccountActiveStatus(
        widget.initialWorker.email,
        newValue,
        context, // Pass context for Snackbar
      );
      // Success is handled inside the controller, which shows a Snackbar.
    } catch (e) {
      // Revert the state if update fails
      setState(() {
        _isAccountActive = !newValue;
      });
      // Error handling is inside the controller.
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WorkerModel w = _currentWorker;
    return Scaffold(
      body: Stack(
        children: [
          // Animated Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0F4F8),
                  Color(0xFFE1E8ED),
                  Color(0xFFD5E1EA),
                ],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _bubbleController,
            builder: (context, child) {
              return CustomPaint(
                painter: BubblePainter(bubbles, _bubbleController.value),
                child: Container(),
              );
            },
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(
                              Icons.arrow_back,
                              color: Color(0xFF1E90FF),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Worker Profile',
                        style: TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),

                      GestureDetector(
                        onTap: () async {
                          // Navigate to edit screen and wait for the updated model
                          final updatedWorker = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => EditProfileScreen(
                                    worker: w,
                                  ), // Pass current model
                            ),
                          );

                          // Update UI if data was successfully updated in Firebase and returned
                          if (updatedWorker != null &&
                              updatedWorker is WorkerModel) {
                            setState(() {
                              _currentWorker = updatedWorker;
                            });
                          }
                        },

                        child: Container(
                          margin: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(Icons.edit, color: Color(0xFF1E90FF)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.5, end: 1.0).animate(
                      CurvedAnimation(
                        parent: _scaleController,
                        curve: Curves.elasticOut,
                      ),
                    ),
                    child: Column(
                      children: [
                        GlassyContainer(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF1E90FF,
                                          ).withOpacity(0.4),
                                          blurRadius: 40,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 65,
                                      backgroundColor: const Color(
                                        0xFF87CEFA,
                                      ).withOpacity(0.3),
                                      child: CircleAvatar(
                                        radius: 62,
                                        // Use Model's File (if just taken) or URL (from Firebase)
                                        backgroundImage:
                                            w.profileImageFile != null
                                                ? FileImage(w.profileImageFile!)
                                                    as ImageProvider
                                                : (w.profilePhotoUrl != null &&
                                                    w
                                                        .profilePhotoUrl!
                                                        .isNotEmpty)
                                                ? NetworkImage(
                                                  w.profilePhotoUrl!,
                                                )
                                                : const NetworkImage(
                                                  'https://ui-avatars.com/api/?name=W&background=1E90FF&color=fff&size=150',
                                                ),
                                        backgroundColor: const Color(
                                          0xFFF0F4F8,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF4CAF50),
                                          Color(0xFF388E3C),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.green.withOpacity(0.5),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Text(
                                w.fullName,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF87CEFA).withOpacity(0.3),
                                      const Color(0xFF1E90FF).withOpacity(0.2),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF1E90FF,
                                    ).withOpacity(0.4),
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  w.role,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF1E90FF),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(
                                              0xFF87CEFA,
                                            ).withOpacity(0.3),
                                            const Color(
                                              0xFF1E90FF,
                                            ).withOpacity(0.2),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(
                                            0xFF1E90FF,
                                          ).withOpacity(0.4),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: const Color(0xFF1E90FF),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Assigned Zone',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                                Text(
                                                  w.zone,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF1E90FF),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    children: [
                                      Switch(
                                        value: _isAccountActive,
                                        onChanged: (value) {
                                          setState(() {
                                            _toggleAccountActive(value);
                                          });
                                        },
                                        activeColor: Colors.white,
                                        activeTrackColor: const Color(
                                          0xFF4CAF50,
                                        ),
                                        inactiveThumbColor: Colors.white,
                                        inactiveTrackColor: const Color(
                                          0xFFD32F2F,
                                        ),
                                      ),
                                      Text(
                                        _isAccountActive
                                            ? 'Active'
                                            : 'InActive',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color:
                                              _isAccountActive
                                                  ? const Color(0xFF4CAF50)
                                                  : const Color(0xFFD32F2F),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Personal Details
                  GlassyContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Personal Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          Icons.phone,
                          '+91 xxxxx xxxxx',
                        ), // Placeholder
                        _buildDetailRow(Icons.email, w.email),
                        _buildDetailRow(
                          Icons.person,
                          'Gender: Male',
                        ), // Placeholder
                        _buildDetailRow(Icons.calendar_today, 'DOB: ${w.dob}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Work Details
                  GlassyContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Work Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(Icons.badge, 'Worker ID: ${w.id}'),
                        _buildDetailRow(
                          Icons.work,
                          'Supervisor: ${w.supervisor}',
                        ),
                        _buildDetailRow(Icons.location_on, 'Zone: ${w.zone}'),
                        _buildDetailRow(Icons.access_time, 'Shift: ${w.shift}'),
                        _buildDetailRow(
                          Icons.calendar_month,
                          'Joined: 01 Jan 2020',
                        ), // Placeholder
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Performance Stats (No Model data used)
                  // ... (Existing Performance Stats logic) ...
                  const SizedBox(height: 16),
                  // Address
                  GlassyContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Address',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(Icons.home, w.addressLine1),
                        _buildDetailRow(Icons.location_city, w.addressLine2),
                        _buildDetailRow(Icons.map, '${w.city} - ${w.pincode}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF87CEFA).withOpacity(0.3),
                  const Color(0xFF1E90FF).withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF1E90FF), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    // ... (Existing _buildStatCard method) ...
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ... (Existing Bubble, BubblePainter, GlassyContainer classes) ...
// Bubble model
class Bubble {
  Offset position;
  double size;
  double speed;
  Color color;

  Bubble({
    required this.position,
    required this.size,
    required this.speed,
    required this.color,
  });

  factory Bubble.random() {
    final random = Random();
    return Bubble(
      position: Offset(random.nextDouble(), random.nextDouble()),
      size: random.nextDouble() * 6 + 4,
      speed: random.nextDouble() * 0.8 + 0.1,
      color: const Color(
        0xFF87CEFA,
      ).withOpacity(random.nextDouble() * 0.3 + 0.1),
    );
  }
}

// Bubble painter
class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  final double progress;

  BubblePainter(this.bubbles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var bubble in bubbles) {
      final y =
          ((bubble.position.dy * size.height) -
              (progress * bubble.speed * size.height)) %
          size.height;
      final x = bubble.position.dx * size.width;
      paint.color = bubble.color;
      canvas.drawCircle(Offset(x, y), bubble.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BubblePainter oldDelegate) => true;
}

// GlassyContainer
class GlassyContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool enableBlur;

  const GlassyContainer({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.enableBlur = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter:
            enableBlur
                ? ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0)
                : ImageFilter.blur(sigmaX: 0.0, sigmaY: 0.0),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.7),
                Colors.white.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.8),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                blurRadius: 10,
                offset: const Offset(-3, -3),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(3, 3),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
