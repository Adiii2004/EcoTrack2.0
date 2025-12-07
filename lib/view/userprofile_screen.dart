import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ecotrack/view/editprofile_screen.dart';
import 'package:ecotrack/view/login_screen.dart';
import 'package:ecotrack/view/mycomplaint_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../model/usernamemodel.dart';
import '../model/userprofilemodel.dart';
import 'setting_screen.dart';

class UserprofileScreen extends StatefulWidget {
  final Usernamemodel? usernamemodelObj;

  const UserprofileScreen({super.key, required this.usernamemodelObj});

  @override
  State<UserprofileScreen> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<UserprofileScreen>
    with SingleTickerProviderStateMixin {

  // Future to hold the result of the data fetch
  late Future<DocumentSnapshot<Map<String, dynamic>>> _userDataFuture;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();

    // Initialize the Future, which starts the data fetching immediately
    _loadUserData();
  }

  // Method to load user data (can be called to refresh)
  void _loadUserData() {
    setState(() {
      _userDataFuture = _fetchUserData();
    });
  }

  // Separate method to handle asynchronous fetching (called by initState)
  Future<DocumentSnapshot<Map<String, dynamic>>> _fetchUserData() async {
    final email = widget.usernamemodelObj?.email;
    if (email == null || email.isEmpty) {
      // Return a non-existent snapshot if email is missing
      return Future.error("User email is missing for data fetch.");
    }
    // Call the model method to get data
    return Userprofilemodel().getCitizenData(email);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Helper method to build the main content once data is loaded
  Widget _buildContent(DocumentSnapshot<Map<String, dynamic>> userDataobj) {
    // Check for document existence
    final exists = userDataobj.exists;

    // Safely retrieve data
    final userFullName =
        exists
            ? userDataobj['fullName']
            : widget.usernamemodelObj?.username ?? 'User';
    final userEmail =
        exists ? userDataobj['email'] : widget.usernamemodelObj?.email ?? 'N/A';
    final userPhone = exists ? userDataobj['phone'] : 'N/A';
    final userCity = exists ? userDataobj['city'] : 'N/A';
    final userAddress = exists ? userDataobj['address'] : 'N/A';
    final profilePicUrl = exists ? userDataobj['profilePic'] ?? '' : '';

    String createdAtText = 'N/A';
    if (exists) {
      final createdAt = userDataobj['createdAt'];
      if (createdAt is Timestamp) {
        createdAtText = DateFormat('MMM d, yyyy').format(createdAt.toDate());
      } else if (createdAt is String) {
        createdAtText = createdAt;
      }
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildProfileCard(userFullName, userCity, profilePicUrl),
            const SizedBox(height: 20),
            _buildStatsGrid(),
            const SizedBox(height: 20),
            _buildAccountInfo(userEmail, userPhone, userAddress, createdAtText),
            const SizedBox(height: 20),
            _buildQuickActions(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: SafeArea(
        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: _userDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error loading profile: ${snapshot.error.toString()}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            } else if (snapshot.hasData) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildContent(snapshot.data!),
                ),
              );
            } else {
              return const Center(child: Text('No user data found.'));
            }
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildGlassIconButton(Icons.arrow_back, () {
          Navigator.of(context).pop();
        }),
        const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2E7D32),
          ),
        ),
        _buildGlassIconButton(Icons.edit, () async {
          // Navigate to edit profile and refresh when returning
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return EditProfilePage(
                  usernamemodelObj: widget.usernamemodelObj!,
                );
              },
            ),
          );
          
          // Refresh data when coming back from edit screen
          if (result == true || result == null) {
            _loadUserData();
          }
        }),
      ],
    );
  }

  Widget _buildGlassIconButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: const Color(0xFF2E7D32), size: 20),
      ),
    );
  }

  Widget _buildProfileCard(String fullName, String city, String profilePicUrl) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.white.withOpacity(0.9)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFBDBDBD),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipOval(
                child: profilePicUrl.isNotEmpty
                    ? Image.network(
                        profilePicUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          );
                        },
                      )
                    : const Icon(Icons.person, size: 40, color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              fullName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'ID: EC0202024-44201',
              style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
            ),
            const SizedBox(height: 4),
            Text(
              city,
              style: const TextStyle(fontSize: 12, color: Color(0xFF757575)),
            ),
            const SizedBox(height: 16),
            _buildGlassButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.eco, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text(
            'Eco Warrior',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: [
        _buildStatCard('Total', '850', Icons.folder, const Color(0xFF66BB6A)),
        _buildStatCard('Total', '12', Icons.delete, const Color(0xFF66BB6A)),
        _buildStatCard(
          'Rewarded',
          '15',
          Icons.card_giftcard,
          const Color(0xFF66BB6A),
        ),
        _buildStatCard(
          'Deposited',
          '15',
          Icons.archive,
          const Color(0xFF2196F3),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      builder: (context, val, child) {
        return Opacity(
          opacity: val,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - val)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.white.withOpacity(0.8)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757575),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountInfo(
    String email,
    String phone,
    String address,
    String createdAt,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.white.withOpacity(0.9)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account Information',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.email, email),
          _buildInfoRow(Icons.phone, phone),
          _buildInfoRow(Icons.home, address),
          _buildInfoRow(Icons.language, 'English'),
          _buildInfoRow(Icons.calendar_today, 'Joined: $createdAt'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF66BB6A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF66BB6A)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Color(0xFF424242)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    void handleActionTap(String label) async {
      Widget? destination;
      if (label == 'Edit Profile') {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) {
              return EditProfilePage(
                usernamemodelObj: widget.usernamemodelObj!,
              );
            },
          ),
        );
        // Refresh data after edit
        if (result == true || result == null) {
          _loadUserData();
        }
        return;
      } else if (label == 'Complaint History') {
        destination = MyComplaintsScreen(
          usernamemodelObj: widget.usernamemodelObj,
        );
      } else if (label == 'Settings') {
        destination = SettingsPage(usernamemodelObj: widget.usernamemodelObj);
      } else if (label == 'Logout') {
        await FirebaseAuth.instance.signOut();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) {
              return const LoginScreen();
            },
          ),
          (route) => false,
        );
        return;
      }

      if (destination != null) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => destination!),
        );
      }
    }

    final actions = [
      {
        'icon': Icons.edit,
        'label': 'Edit Profile',
        'subtitle': 'Update your information',
        'color': const Color(0xFF66BB6A),
        'onTap': () => handleActionTap('Edit Profile'),
      },
      {
        'icon': Icons.history,
        'label': 'Complaint History',
        'subtitle': 'View past complaints',
        'color': const Color(0xFF2196F3),
        'onTap': () => handleActionTap('Complaint History'),
      },
      {
        'icon': Icons.settings,
        'label': 'Settings',
        'subtitle': 'App preferences',
        'color': const Color(0xFF757575),
        'onTap': () => handleActionTap('Settings'),
      },
      {
        'icon': Icons.logout,
        'label': 'Logout',
        'subtitle': 'Sign out of your account',
        'color': const Color(0xFFF44336),
        'onTap': () => handleActionTap('Logout'),
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.white.withOpacity(0.9)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 12),
          ...actions.map(
            (action) => _buildActionTile(
              action['icon'] as IconData,
              action['label'] as String,
              action['subtitle'] as String,
              action['color'] as Color,
              action['onTap'] as VoidCallback,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    IconData icon,
    String label,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, child) {
        return Opacity(opacity: value, child: child);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          title: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF212121),
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF757575)),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: color.withOpacity(0.5),
          ),
        ),
      ),
    );
  }
}