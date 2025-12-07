import 'package:cloud_firestore/cloud_firestore.dart';

class EcoProgressController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user's complete progress data - Using email as document ID
  Future<Map<String, dynamic>?> getUserProgressData(String email) async {
    try {
      // Direct access using email as document ID from citizenProgress
      DocumentSnapshot doc =
          await _firestore
              .collection('citizenProgress') // ✅ Changed
              .doc(email)
              .get();

      if (!doc.exists) return null;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

      // Fetch profile pic from citizens collection
      String? profilePic;
      try {
        DocumentSnapshot citizenDoc =
            await _firestore.collection('citizens').doc(email).get();

        if (citizenDoc.exists) {
          Map<String, dynamic> citizenData =
              citizenDoc.data() as Map<String, dynamic>;
          profilePic = citizenData['profilePic'];
        }
      } catch (e) {
        print('Error fetching profile pic: $e');
      }

      return {
        'fullName': data['fullName'] ?? 'User',
        'email': data['email'] ?? '',
        'ecoPoints': data['ecoPoints'] ?? 0,
        'profilePic': profilePic, // ✅ From citizens collection
        // Weekly progress
        'weeklyPoints':
            data['weeklyPoints'] ??
            {'week1': 0, 'week2': 0, 'week3': 0, 'week4': 0},

        // Points breakdown
        'pointsBreakdown':
            data['pointsBreakdown'] ??
            {
              'complaints': 0,
              'cleanupActions': 0,
              'shareAwareness': 0,
              'reduceFootprint': 0,
            },

        // Achievements
        'achievements':
            data['achievements'] ??
            {
              'verifiedComplaints': 0,
              'cleanupTrips': 0,
              'sharesCount': 0,
              'carbonReduction': 0,
            },
      };
    } catch (e) {
      print('Error fetching progress data: $e');
      return null;
    }
  }

  // Update user points when they complete an action - Using email as document ID
  Future<bool> addPoints(String email, String action, int points) async {
    try {
      // Direct access using email as document ID from citizenProgress
      DocumentSnapshot doc =
          await _firestore
              .collection('citizenProgress') // ✅ Changed
              .doc(email)
              .get();

      if (!doc.exists) return false;

      Map<String, dynamic> currentData = doc.data() as Map<String, dynamic>;

      int currentPoints = currentData['ecoPoints'] ?? 0;
      Map<String, dynamic> breakdown = Map<String, dynamic>.from(
        currentData['pointsBreakdown'] ?? {},
      );

      // Update total points
      int newTotal = currentPoints + points;

      // Update specific breakdown
      String breakdownKey = _getBreakdownKey(action);
      int currentBreakdownPoints = breakdown[breakdownKey] ?? 0;
      breakdown[breakdownKey] = currentBreakdownPoints + points;

      // Direct update using email as document ID
      await _firestore.collection('citizenProgress').doc(email).update({
        'ecoPoints': newTotal,
        'pointsBreakdown': breakdown,
        'lastUpdated': FieldValue.serverTimestamp(), // ✅ Track updates
      });

      return true;
    } catch (e) {
      print('Error adding points: $e');
      return false;
    }
  }

  // Update weekly points - Using email as document ID
  Future<bool> updateWeeklyPoints(String email, String week, int points) async {
    try {
      // Direct update using email as document ID from citizenProgress
      await _firestore.collection('citizenProgress').doc(email).update({
        'weeklyPoints.$week': FieldValue.increment(points),
        'lastUpdated': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating weekly points: $e');
      return false;
    }
  }

  // Update achievements count - Using email as document ID
  Future<bool> updateAchievement(
    String email,
    String achievementType,
    int increment,
  ) async {
    try {
      // Direct update using email as document ID from citizenProgress
      await _firestore.collection('citizenProgress').doc(email).update({
        'achievements.$achievementType': FieldValue.increment(increment),
        'lastUpdated': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error updating achievement: $e');
      return false;
    }
  }

  String _getBreakdownKey(String action) {
    switch (action.toLowerCase()) {
      case 'complaint':
        return 'complaints';
      case 'cleanup':
        return 'cleanupActions';
      case 'share':
        return 'shareAwareness';
      case 'footprint':
        return 'reduceFootprint';
      default:
        return 'complaints';
    }
  }

  // Get chart data for weekly progress
  List<Map<String, dynamic>> getWeeklyChartData(
    Map<String, dynamic>? weeklyPoints,
  ) {
    if (weeklyPoints == null) {
      return [
        {'xLabel': 'Week 1', 'yValue': 0.0},
        {'xLabel': 'Week 2', 'yValue': 0.0},
        {'xLabel': 'Week 3', 'yValue': 0.0},
        {'xLabel': 'Week 4', 'yValue': 0.0},
      ];
    }

    return [
      {'xLabel': 'Week 1', 'yValue': (weeklyPoints['week1'] ?? 0).toDouble()},
      {'xLabel': 'Week 2', 'yValue': (weeklyPoints['week2'] ?? 0).toDouble()},
      {'xLabel': 'Week 3', 'yValue': (weeklyPoints['week3'] ?? 0).toDouble()},
      {'xLabel': 'Week 4', 'yValue': (weeklyPoints['week4'] ?? 0).toDouble()},
    ];
  }

  // Calculate achievements based on counts
  List<Map<String, dynamic>> getAchievements(
    Map<String, dynamic>? achievements,
  ) {
    if (achievements == null) return [];

    List<Map<String, dynamic>> achievementsList = [];

    int complaints = achievements['verifiedComplaints'] ?? 0;
    if (complaints >= 10) {
      achievementsList.add({
        'icon': 'shield_outlined',
        'title': 'Eco Hero',
        'subtitle': '$complaints Verified Actions',
      });
    }

    int cleanups = achievements['cleanupTrips'] ?? 0;
    if (cleanups >= 5) {
      achievementsList.add({
        'icon': 'delete_sweep_outlined',
        'title': 'Waste Warrior',
        'subtitle': '$cleanups Complaints Filed',
      });
    }

    int reduction = achievements['carbonReduction'] ?? 0;
    if (reduction >= 20) {
      achievementsList.add({
        'icon': 'water_drop_outlined',
        'title': 'Water Saver',
        'subtitle': '$reduction% Reduction',
      });
    }

    // Add daily streak if user is active
    achievementsList.add({
      'icon': 'timelapse',
      'title': 'Daily Streak',
      'subtitle': '7 Days Active',
    });

    return achievementsList;
  }

  // Get milestones based on current points and achievements
  List<Map<String, dynamic>> getUpcomingMilestones(
    int currentPoints,
    Map<String, dynamic>? achievements,
  ) {
    List<Map<String, dynamic>> milestones = [];

    int complaints = achievements?['verifiedComplaints'] ?? 0;
    if (complaints < 10) {
      milestones.add({
        'icon': 'campaign',
        'title': 'File ${10 - complaints} more complaints',
        'points': '+${(10 - complaints) * 10} pts',
        'isBadge': false,
      });
    }

    int reduction = achievements?['carbonReduction'] ?? 0;
    if (reduction < 10) {
      milestones.add({
        'icon': 'eco_rounded',
        'title': 'Reduce CO2 by 10%',
        'points': '+20 pts',
        'isBadge': false,
      });
    }

    // Check for next tier
    if (currentPoints < 100) {
      milestones.add({
        'icon': 'star',
        'title': 'Earn ${100 - currentPoints} more points',
        'points': 'Unlock Eco Warrior Badge',
        'isBadge': true,
      });
    } else if (currentPoints < 300) {
      milestones.add({
        'icon': 'star',
        'title': 'Earn ${300 - currentPoints} more points',
        'points': 'Unlock Eco Hero Badge',
        'isBadge': true,
      });
    }

    return milestones;
  }

  // Calculate total points for current month
  int calculateMonthlyTotal(Map<String, dynamic>? pointsBreakdown) {
    if (pointsBreakdown == null) return 0;

    int total = 0;
    pointsBreakdown.forEach((key, value) {
      total += (value as int?) ?? 0;
    });

    return total;
  }

  // Initialize user document with email as document ID in citizenProgress
  Future<bool> initializeUserDocument(String email, String fullName) async {
    try {
      // Check if document already exists in citizenProgress
      DocumentSnapshot doc =
          await _firestore
              .collection('citizenProgress') // ✅ Changed
              .doc(email)
              .get();

      if (doc.exists) return true; // Already initialized

      // Create new document with email as ID in citizenProgress
      await _firestore.collection('citizenProgress').doc(email).set({
        'email': email,
        'fullName': fullName,
        'ecoPoints': 0,
        'weeklyPoints': {'week1': 0, 'week2': 0, 'week3': 0, 'week4': 0},
        'pointsBreakdown': {
          'complaints': 0,
          'cleanupActions': 0,
          'shareAwareness': 0,
          'reduceFootprint': 0,
        },
        'achievements': {
          'verifiedComplaints': 0,
          'cleanupTrips': 0,
          'sharesCount': 0,
          'carbonReduction': 0,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('Error initializing user document: $e');
      return false;
    }
  }

  // Helper method to sync profile pic from citizens to citizenProgress
  Future<bool> syncProfilePic(String email) async {
    try {
      // Get profile pic from citizens collection
      DocumentSnapshot citizenDoc =
          await _firestore.collection('citizens').doc(email).get();

      if (!citizenDoc.exists) return false;

      Map<String, dynamic> citizenData =
          citizenDoc.data() as Map<String, dynamic>;
      String? profilePic = citizenData['profilePic'];

      if (profilePic != null && profilePic.isNotEmpty) {
        // Update citizenProgress with profile pic
        await _firestore.collection('citizenProgress').doc(email).update({
          'profilePic': profilePic,
          'lastUpdated': FieldValue.serverTimestamp(),
        });

        return true;
      }

      return false;
    } catch (e) {
      print('Error syncing profile pic: $e');
      return false;
    }
  }

  // Helper method to get current week number (1-4)
  String getCurrentWeek() {
    DateTime now = DateTime.now();
    int dayOfMonth = now.day;

    if (dayOfMonth <= 7) {
      return 'week1';
    } else if (dayOfMonth <= 14) {
      return 'week2';
    } else if (dayOfMonth <= 21) {
      return 'week3';
    } else {
      return 'week4';
    }
  }

  // Complete action - adds points, updates weekly and achievements
  Future<bool> completeAction({
    required String email,
    required String actionType,
    required int points,
  }) async {
    try {
      // 1. Add points to total and breakdown
      bool pointsAdded = await addPoints(email, actionType, points);
      if (!pointsAdded) return false;

      // 2. Update current week's points
      String currentWeek = getCurrentWeek();
      await updateWeeklyPoints(email, currentWeek, points);

      // 3. Update relevant achievement
      String achievementType;
      switch (actionType.toLowerCase()) {
        case 'complaint':
          achievementType = 'verifiedComplaints';
          break;
        case 'cleanup':
          achievementType = 'cleanupTrips';
          break;
        case 'share':
          achievementType = 'sharesCount';
          break;
        case 'footprint':
          achievementType = 'carbonReduction';
          break;
        default:
          achievementType = 'verifiedComplaints';
      }

      await updateAchievement(email, achievementType, 1);

      print('✅ Action completed successfully for $email');
      return true;
    } catch (e) {
      print('❌ Error completing action: $e');
      return false;
    }
  }

  // Reset weekly points (call this at the start of each month)
  Future<bool> resetWeeklyPoints(String email) async {
    try {
      await _firestore.collection('citizenProgress').doc(email).update({
        'weeklyPoints': {'week1': 0, 'week2': 0, 'week3': 0, 'week4': 0},
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('Error resetting weekly points: $e');
      return false;
    }
  }

  // Get user's current tier and progress
  Future<Map<String, dynamic>?> getUserTierInfo(String email) async {
    try {
      Map<String, dynamic>? userData = await getUserProgressData(email);
      if (userData == null) return null;

      int currentPoints = userData['ecoPoints'] ?? 0;

      List<Map<String, dynamic>> tiers = [
        {'name': 'Eco Beginner', 'points': 0},
        {'name': 'Eco Warrior', 'points': 100},
        {'name': 'Eco Hero', 'points': 300},
        {'name': 'Eco Champion', 'points': 500},
        {'name': 'Eco Legend', 'points': 1000},
      ];

      String currentTier = 'Eco Beginner';
      String nextTier = 'Eco Warrior';
      int nextTierPoints = 100;
      double progress = 0.0;

      for (int i = 0; i < tiers.length; i++) {
        if (currentPoints >= tiers[i]['points']) {
          currentTier = tiers[i]['name'];

          if (i < tiers.length - 1) {
            nextTier = tiers[i + 1]['name'];
            nextTierPoints = tiers[i + 1]['points'];
            int previousTierPoints = tiers[i]['points'];
            progress =
                (currentPoints - previousTierPoints) /
                (nextTierPoints - previousTierPoints);
          } else {
            nextTier = 'Max Level';
            nextTierPoints = currentPoints;
            progress = 1.0;
          }
        }
      }

      return {
        'currentTier': currentTier,
        'nextTier': nextTier,
        'currentPoints': currentPoints,
        'nextTierPoints': nextTierPoints,
        'progress': progress.clamp(0.0, 1.0),
      };
    } catch (e) {
      print('Error getting user tier info: $e');
      return null;
    }
  }
}
