import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecotrack/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/notification_controller.dart';
import '../controller/worker_task_controller.dart';
import '../model/task_model.dart' as TaskModel; // Alias import for Task model
import '../model/workermodel.dart';
import 'tast_details.dart'; // assuming this is TaskDetailsScreen
import 'worker_notification_screen.dart';
import 'package:intl/intl.dart';
import 'dart:io';

import 'worker_profile.dart';

// Dummy data using WorkerModel structure for the dashboard content
WorkerModel dummyWorker = WorkerModel(
  isAccountActive: true,
  fullName: 'Kunal Adha',
  email: 'kunaladha9@gmail.com',
  role: 'Driver',
  id: "EFD5-B-28C5", // Example from your screenshot
  profilePhotoUrl:
      'https://ui-avatars.com/api/?name=Kunal+Adha&background=4CAF50&color=fff&size=150',
  dob: "13-10-2025",
  zone: "Zone B",
  supervisor: "null",
  addressLine1: "esdffgyunji",
  city: "Zone B",
  pincode: "null",
  shift: "Evening (2 PM - 8 PM)",
);

// =========================================================================
// 3. WORKER DASHBOARD SCREEN (Fixed to use Controller)
// =========================================================================

class WorkerDashboardScreen extends StatefulWidget {
  final WorkerModel? workerModel; // Accepts the WorkerModel from Login

  const WorkerDashboardScreen({super.key, this.workerModel});

  @override
  State<WorkerDashboardScreen> createState() => _WorkerDashboardScreenState();
}

class _WorkerDashboardScreenState extends State<WorkerDashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late WorkerModel _worker; // Holds the fetched worker data

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();

    // Initialize worker model with passed data or dummy data
    _worker = widget.workerModel ?? dummyWorker;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Provider.of<WorkerTaskController>(
        context,
        listen: false,
      );

      log("🔵 Dashboard initState: Worker email = ${_worker.email}");
      // Worker चा email (जो Login Screen वरून आला आहे) सेट करा.
      controller.setWorkerEmail(_worker.email);
    });

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      drawer: _buildDrawer(context),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24.0),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Consumer<WorkerTaskController>(
                builder: (context, controller, child) {
                  // ❌ REMOVE THIS LINE:
                  // _updateTaskSummary(controller.assignedTasks);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGreetingSection(),
                      _buildSummaryCards(), // 🔥 Now using StreamBuilder
                      _buildTasksSection(controller),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        if (index == 0) {
          setState(() {
            _currentIndex = 0;
          });
        } else if (index == 1) {
          setState(() {
            _currentIndex = 1;
          });
          Navigator.push(
            context,
            MaterialPageRoute(
              // FullAssignedTasksScreen fetches data via Consumer itself
              builder: (context) => const FullAssignedTasksScreen(),
            ),
          ).then((_) {
            setState(() {
              _currentIndex = 0;
            });
          });
        } else if (index == 2) {
          setState(() {
            _currentIndex = 2;
          });
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) =>
                      WorkerNotificationScreen(workerEmail: _worker.email),
            ),
          ).then((_) {
            setState(() {
              _currentIndex = 0;
            });
          });
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WorkerProfileScreen(initialWorker: _worker),
            ),
          );
          setState(() {
            _currentIndex = 0;
          });
        }
      },
      selectedItemColor: const Color(0xFF1E90FF),
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_rounded),
          label: 'Tasks',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications_rounded),
          label: 'Notifications',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final NotificationController notificationController =
        NotificationController(); // 🔥

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
      leading: Builder(
        builder:
            (context) => Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E90FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E90FF)),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
      ),
      title: const Text(
        'Dashboard',
        style: TextStyle(
          color: Color(0xFF1F2937),
          fontWeight: FontWeight.bold,
          fontSize: 22,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        // 🔥 REAL-TIME NOTIFICATION BADGE
        StreamBuilder<int>(
          stream: notificationController.getUnreadCountStream(_worker.email),
          builder: (context, snapshot) {
            int unreadCount = snapshot.data ?? 0;

            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 15),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E90FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.notifications_rounded,
                        color: Color(0xFF1E90FF),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => WorkerNotificationScreen(
                                  workerEmail: _worker.email,
                                ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // 🔥 DYNAMIC BADGE
                if (unreadCount > 0)
                  Positioned(
                    right: 20,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF5252), Color(0xFFD32F2F)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 99 ? '99+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // 🔥 COMPLETE _buildDrawer() METHOD
  Widget _buildDrawer(BuildContext context) {
    // 🔥 CREATE NOTIFICATION CONTROLLER INSTANCE
    final NotificationController notificationController =
        NotificationController();

    return Drawer(
      child: Container(
        padding: const EdgeInsets.only(top: 30),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0F4F8), Color(0xFFE1E8ED), Color(0xFFD5E1EA)],
          ),
        ),
        child: Column(
          children: [
            // Profile Section
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            WorkerProfileScreen(initialWorker: _worker),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.7),
                      Colors.white.withOpacity(0.4),
                    ],
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF87CEEB).withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFB8D4E8), Color(0xFF87CEEB)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF87CEEB).withOpacity(0.3),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: CircleAvatar(
                          backgroundImage: NetworkImage(
                            _worker.profilePhotoUrl ??
                                'https://ui-avatars.com/api/?name=W&background=1E90FF&color=fff&size=150',
                          ),
                          radius: 42,
                          backgroundColor: const Color(0xFFF0F4F8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _worker.fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF87CEEB).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF87CEEB).withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _worker.role,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF34495E),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                children: [
                  // Dashboard Item
                  _buildRefinedDrawerItem(
                    context: context,
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),

                  // Tasks Item
                  _buildRefinedDrawerItem(
                    context: context,
                    icon: Icons.assignment_rounded,
                    title: 'Tasks',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FullAssignedTasksScreen(),
                        ),
                      );
                    },
                  ),

                  // 🔥 NOTIFICATION ITEM WITH REAL-TIME BADGE
                  StreamBuilder<int>(
                    stream: notificationController.getUnreadCountStream(
                      _worker.email,
                    ),
                    builder: (context, snapshot) {
                      int unreadCount = snapshot.data ?? 0;

                      return _buildRefinedDrawerItem(
                        context: context,
                        icon: Icons.notifications_rounded,
                        title: 'Notifications',
                        badge:
                            unreadCount > 0
                                ? unreadCount.toString()
                                : null, // 🔥 DYNAMIC BADGE
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => WorkerNotificationScreen(
                                    workerEmail:
                                        _worker.email, // ✅ CORRECT EMAIL
                                  ),
                            ),
                          );
                        },
                      );
                    },
                  ),

                  // Profile Item
                  _buildRefinedDrawerItem(
                    context: context,
                    icon: Icons.person_rounded,
                    title: 'Profile',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  WorkerProfileScreen(initialWorker: _worker),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  // Divider
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Divider(
                      color: const Color(0xFF87CEEB).withOpacity(0.3),
                      thickness: 1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Settings Item
                  _buildRefinedDrawerItem(
                    context: context,
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),

                  // Help & Support Item
                  _buildRefinedDrawerItem(
                    context: context,
                    icon: Icons.help_rounded,
                    title: 'Help & Support',
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),

            // Logout Button
            Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFF8A80).withOpacity(0.85),
                    const Color(0xFFFF5252).withOpacity(0.85),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF5252).withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Logout',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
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
    );
  }

  Widget _buildRefinedDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) {
    // ... (Your existing _buildRefinedDrawerItem method - unchanged for brevity)
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF87CEEB).withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF87CEEB).withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          splashColor: const Color(0xFF87CEEB).withOpacity(0.1),
          highlightColor: const Color(0xFF87CEEB).withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB8D4E8), Color(0xFF87CEEB)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF87CEEB).withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3E50),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8A80), Color(0xFFFF5252)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF5252).withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (badge == null)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: const Color(0xFF87CEEB).withOpacity(0.5),
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(
              _worker.profilePhotoUrl ??
                  'https://ui-avatars.com/api/?name=W&background=1E90FF&color=fff&size=150',
            ),
            radius: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${_worker.fullName}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _worker.role,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ FIX 4: _buildTasksSection now correctly takes the Controller argument
  Widget _buildTasksSection(WorkerTaskController controller) {
    final List<TaskModel.Task> assignedTasks = controller.assignedTasks;
    final bool isLoading = controller.isLoading;

    // Display only the first 3 tasks for the dashboard view
    final displayTasks =
        assignedTasks.length > 3 ? assignedTasks.sublist(0, 3) : assignedTasks;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Assigned Tasks',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF87CEFA), Color(0xFF1E90FF)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E90FF).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FullAssignedTasksScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'View All',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          if (isLoading && assignedTasks.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(color: Color(0xFF1E90FF)),
              ),
            ),

          if (!isLoading && assignedTasks.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  'No tasks assigned to you yet.',
                  style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
                ),
              ),
            ),

          if (displayTasks.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayTasks.length,
              itemBuilder: (context, index) {
                final task = displayTasks[index];
                return TweenAnimationBuilder(
                  duration: Duration(milliseconds: 400 + (index * 100)),
                  tween: Tween<double>(begin: 0, end: 1),
                  curve: Curves.easeOutCubic,
                  builder: (context, double value, child) {
                    return Transform.translate(
                      offset: Offset(0, 50 * (1 - value)),
                      child: Opacity(opacity: value, child: child),
                    );
                  },
                  child: TaskCard(
                    task: task,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailsScreen(task: task),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('workers')
              .where('loginEmail', isEqualTo: _worker.email)
              .limit(1)
              .snapshots(),
      builder: (context, snapshot) {
        // Default values
        int firestoreTotal = 0;
        int firestoreSolved = 0;
        int firestorePending = 0;

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          final workerData =
              snapshot.data!.docs.first.data() as Map<String, dynamic>;

          // Parse total
          if (workerData['total'] is int) {
            firestoreTotal = workerData['total'];
          } else if (workerData['total'] is String) {
            firestoreTotal = int.tryParse(workerData['total']) ?? 0;
          }

          // Parse solved
          if (workerData['solve'] is int) {
            firestoreSolved = workerData['solve'];
          } else if (workerData['solve'] is String) {
            firestoreSolved = int.tryParse(workerData['solve']) ?? 0;
          }

          // Parse pending
          if (workerData.containsKey('pending') &&
              workerData['pending'] != null) {
            if (workerData['pending'] is int) {
              firestorePending = workerData['pending'];
            } else if (workerData['pending'] is String) {
              firestorePending = int.tryParse(workerData['pending']) ?? 0;
            }
          }

          log(
            '📊 Firestore Stats: Total=$firestoreTotal, Solved=$firestoreSolved, Pending=$firestorePending',
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryCard(
                icon: Icons.assignment_rounded,
                label: 'Total Tasks',
                value: firestoreTotal.toString(), // 🔥 From Firestore
                color: const Color(0xFF1E90FF),
                gradient: const LinearGradient(
                  colors: [Color(0xFF87CEFA), Color(0xFF1E90FF)],
                ),
              ),
              _buildSummaryCard(
                icon: Icons.check_circle_rounded,
                label: 'Completed',
                value: firestoreSolved.toString(), // 🔥 From Firestore
                color: const Color(0xFF388E3C),
                gradient: const LinearGradient(
                  colors: [Color(0xFFC8E6C9), Color(0xFF388E3C)],
                ),
              ),
              _buildSummaryCard(
                icon: Icons.pending_actions_rounded,
                label: 'Pending',
                value: firestorePending.toString(), // 🔥 From Firestore
                color: const Color(0xFFD32F2F),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFEBEE), Color(0xFFD32F2F)],
                ),
              ),
              _buildSummaryCard(
                icon: Icons.star_rounded,
                label: 'Points',
                value: (firestoreSolved * 30).toString(), // 🔥 Calculated
                color: const Color(0xFFFFA000),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF9C4), Color(0xFFFFA000)],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Gradient gradient,
  }) {
    return Container(
      width: 80,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// 4. TASK CARD WIDGET
// =========================================================================

class TaskCard extends StatelessWidget {
  final TaskModel.Task task; // ✅ Correct model type
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    String datePart =
        taskDate == today ? 'Today' : DateFormat('d MMM').format(dateTime);
    String timePart = DateFormat('h:mm a').format(dateTime);

    return '$datePart, $timePart';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Hero(
                    tag: 'task_${task.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        task.imageUrl,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.grey.shade300,
                                  Colors.grey.shade400,
                                ],
                              ),
                            ),
                            child: const Icon(
                              Icons.image_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          task.location,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: task.statusColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                task.status,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: task.statusTextColor,
                                ),
                              ),
                            ),
                            Text(
                              _formatDateTime(task.dateTime),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF9CA3AF),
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
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// FULL ASSIGNED TASKS SCREEN
// =========================================================================

// =========================================================================
// POLISHED FULL ASSIGNED TASKS SCREEN
// =========================================================================

class FullAssignedTasksScreen extends StatefulWidget {
  const FullAssignedTasksScreen({super.key});

  @override
  State<FullAssignedTasksScreen> createState() =>
      _FullAssignedTasksScreenState();
}

class _FullAssignedTasksScreenState extends State<FullAssignedTasksScreen>
    with SingleTickerProviderStateMixin {
  String selectedFilter = 'All';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  List<TaskModel.Task> _filterTasks(List<TaskModel.Task> tasks) {
    if (selectedFilter == 'All') {
      return tasks;
    }
    return tasks.where((task) => task.status == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: Consumer<WorkerTaskController>(
        builder: (context, controller, child) {
          final allTasks = controller.assignedTasks;
          final filteredTasks = _filterTasks(allTasks);
          final isLoading = controller.isLoading;

          return Column(
            children: [
              // Filter Section
              _buildFilterSection(allTasks),

              // Tasks List
              Expanded(
                child: _buildTasksList(
                  filteredTasks: filteredTasks,
                  isLoading: isLoading,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1E90FF).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF1E90FF),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: const Text(
        'All Assigned Tasks',
        style: TextStyle(
          color: Color(0xFF1F2937),
          fontWeight: FontWeight.bold,
          fontSize: 22,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1E90FF).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF1E90FF)),
            onPressed: () {
              setState(() {
                _animationController.reset();
                _animationController.forward();
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(List<TaskModel.Task> allTasks) {
    final filters = [
      {'label': 'All', 'icon': Icons.dashboard_rounded},
      {'label': 'Pending', 'icon': Icons.pending_actions_rounded},
      {'label': 'In Progress', 'icon': Icons.hourglass_empty_rounded},
      {'label': 'Resolved', 'icon': Icons.check_circle_rounded},
    ];

    // Calculate counts
    final counts = {
      'All': allTasks.length,
      'Pending': allTasks.where((t) => t.status == 'Pending').length,
      'In Progress': allTasks.where((t) => t.status == 'In Progress').length,
      'Resolved':
          allTasks
              .where((t) => t.status == 'Resolved' || t.status == 'Completed')
              .length,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Tasks',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  filters.map((filter) {
                    final isSelected = selectedFilter == filter['label'];
                    final count = counts[filter['label']] ?? 0;

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _buildFilterChip(
                        label: filter['label'] as String,
                        icon: filter['icon'] as IconData,
                        count: count,
                        isSelected: isSelected,
                      ),
                    );
                  }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required int count,
    required bool isSelected,
  }) {
    Color getColor() {
      switch (label) {
        case 'Pending':
          return const Color(0xFFD32F2F);
        case 'In Progress':
          return const Color(0xFFFFA000);
        case 'Resolved':
          return const Color(0xFF388E3C);
        default:
          return const Color(0xFF1E90FF);
      }
    }

    final color = getColor();

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = label;
          _animationController.reset();
          _animationController.forward();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? LinearGradient(
                    colors: [color, color.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade300,
            width: 1.5,
          ),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                  : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: isSelected ? Colors.white : color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? Colors.white.withOpacity(0.3)
                        : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksList({
    required List<TaskModel.Task> filteredTasks,
    required bool isLoading,
  }) {
    if (isLoading && filteredTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                valueColor: AlwaysStoppedAnimation<Color>(
                  const Color(0xFF1E90FF),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Loading tasks...',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (filteredTasks.isEmpty) {
      return _buildEmptyState();
    }

    return FadeTransition(
      opacity: _animationController,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        itemCount: filteredTasks.length,
        itemBuilder: (context, index) {
          final task = filteredTasks[index];
          return TweenAnimationBuilder(
            duration: Duration(milliseconds: 300 + (index * 50)),
            tween: Tween<double>(begin: 0, end: 1),
            curve: Curves.easeOutCubic,
            builder: (context, double value, child) {
              return Transform.translate(
                offset: Offset(0, 30 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: EnhancedTaskCard(
              task: task,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailsScreen(task: task),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.assignment_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            selectedFilter == 'All'
                ? 'No Tasks Assigned'
                : 'No $selectedFilter Tasks',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              selectedFilter == 'All'
                  ? 'You don\'t have any tasks assigned yet.\nCheck back later for new assignments.'
                  : 'No tasks with "$selectedFilter" status.\nTry selecting a different filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// ENHANCED TASK CARD WIDGET
// =========================================================================

class EnhancedTaskCard extends StatelessWidget {
  final TaskModel.Task task;
  final VoidCallback? onTap;

  const EnhancedTaskCard({super.key, required this.task, this.onTap});

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    String datePart =
        taskDate == today ? 'Today' : DateFormat('d MMM').format(dateTime);
    String timePart = DateFormat('h:mm a').format(dateTime);

    return '$datePart, $timePart';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: task.statusColor.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: task.statusColor.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Image
                    Hero(
                      tag: 'task_${task.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                task.statusColor.withOpacity(0.1),
                                task.statusColor.withOpacity(0.05),
                              ],
                            ),
                          ),
                          child: Image.network(
                            task.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.grey.shade300,
                                      Colors.grey.shade400,
                                    ],
                                  ),
                                ),
                                child: const Icon(
                                  Icons.image_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  task.location,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatDateTime(task.dateTime),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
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

                const SizedBox(height: 12),

                // Bottom Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: task.statusColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: task.statusColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(task.status),
                            size: 14,
                            color: task.statusTextColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            task.status,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: task.statusTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Category Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E90FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.category_rounded,
                            size: 14,
                            color: const Color(0xFF1E90FF),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            task.category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E90FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Pending':
        return Icons.pending_actions_rounded;
      case 'In Progress':
        return Icons.hourglass_empty_rounded;
      case 'Resolved':
      case 'Completed':
        return Icons.check_circle_rounded;
      default:
        return Icons.info_rounded;
    }
  }
}
