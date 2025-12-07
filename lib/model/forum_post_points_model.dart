import 'package:cloud_firestore/cloud_firestore.dart';

class ForumPostPointsModel {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Points awarded for creating a forum post
  static const int FORUM_POST_POINTS = 5;

  // ============================================================
  // 🎯 GET CURRENT WEEK NUMBER (1-4)
  // ============================================================
  int _getCurrentWeekNumber() {
    DateTime now = DateTime.now();
    int dayOfMonth = now.day;
    int weekNumber = ((dayOfMonth - 1) ~/ 7) + 1;
    return weekNumber.clamp(1, 4);
  }

  // ============================================================
  // 🎯 ADD ECO POINTS TO CITIZEN FOR FORUM POST
  // ============================================================
  Future<bool> addForumPostPoints({required String citizenEmail}) async {
    try {
      print('🎯 Starting to add forum post points for: $citizenEmail');

      if (citizenEmail.isEmpty) {
        print('❌ Citizen email is empty');
        return false;
      }

      print('🏆 Points to award: $FORUM_POST_POINTS points');

      // 1️⃣ Update ecoPoints in citizens collection
      print('📝 Step 1: Updating citizens collection...');
      final citizenRef = _firestore.collection('citizens').doc(citizenEmail);
      final citizenDoc = await citizenRef.get();

      if (citizenDoc.exists) {
        await citizenRef.update({
          'ecoPoints': FieldValue.increment(FORUM_POST_POINTS),
        });
        print('✅ Added $FORUM_POST_POINTS points to citizens collection');
      } else {
        print('⚠️ Citizen document does not exist: $citizenEmail');
        // You can choose to create the document or just skip
      }

      // 2️⃣ Update citizenProgress collection
      print('📝 Step 2: Updating citizenProgress collection...');
      final progressRef = _firestore
          .collection('citizenProgress')
          .doc(citizenEmail);
      final progressDoc = await progressRef.get();

      if (progressDoc.exists) {
        print('📄 CitizenProgress document exists, updating...');

        // Get current week number (1-4)
        int currentWeek = _getCurrentWeekNumber();
        String weekField = 'week$currentWeek';

        print('📅 Current week: $currentWeek (field: $weekField)');

        // Update ecoPoints, shareAwareness in pointsBreakdown, and current week
        await progressRef.update({
          'ecoPoints': FieldValue.increment(FORUM_POST_POINTS),
          'pointsBreakdown.shareAwareness': FieldValue.increment(
            FORUM_POST_POINTS,
          ),
          'weeklyPoints.$weekField': FieldValue.increment(FORUM_POST_POINTS),
        });
        print(
          '✅ Added $FORUM_POST_POINTS points to: ecoPoints, shareAwareness, and $weekField',
        );
      } else {
        print('📝 CitizenProgress document does not exist, creating new...');

        int currentWeek = _getCurrentWeekNumber();

        await progressRef.set({
          'email': citizenEmail,
          'fullName': '', // Will be updated later
          'ecoPoints': FORUM_POST_POINTS,
          'pointsBreakdown': {
            'complaints': 0,
            'cleanupActions': 0,
            'reduceFootprint': 0,
            'shareAwareness': FORUM_POST_POINTS,
          },
          'weeklyPoints': {
            'week1': currentWeek == 1 ? FORUM_POST_POINTS : 0,
            'week2': currentWeek == 2 ? FORUM_POST_POINTS : 0,
            'week3': currentWeek == 3 ? FORUM_POST_POINTS : 0,
            'week4': currentWeek == 4 ? FORUM_POST_POINTS : 0,
          },
        });
        print(
          '✅ Created new citizenProgress document with $FORUM_POST_POINTS points',
        );
      }

      print(
        '🎉 Successfully added $FORUM_POST_POINTS eco points for forum post!',
      );
      return true;
    } catch (e, stackTrace) {
      print('❌ Error adding forum post points: $e');
      print('📍 Stack trace: $stackTrace');
      return false;
    }
  }

  // ============================================================
  // 📊 GET POINTS MESSAGE
  // ============================================================
  String getPointsMessage() {
    return '🎉 +$FORUM_POST_POINTS Eco Points for sharing awareness!';
  }
}
