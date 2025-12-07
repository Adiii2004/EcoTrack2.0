import 'package:cloud_firestore/cloud_firestore.dart';

class CarbonFootprintPointsModel {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============================================================
  // 🎯 CALCULATE POINTS BASED ON CARBON FOOTPRINT
  // ============================================================
  int calculatePointsFromFootprint(double totalFootprint) {
    // Point distribution based on carbon footprint levels
    if (totalFootprint <= 100) {
      return 15; // Excellent - Very Low Footprint
    } else if (totalFootprint <= 150) {
      return 12; // Great - Low Footprint
    } else if (totalFootprint <= 200) {
      return 10; // Good - Low-Moderate Footprint
    } else if (totalFootprint <= 250) {
      return 8; // Moderate Footprint
    } else if (totalFootprint <= 300) {
      return 6; // Moderate-High Footprint
    } else if (totalFootprint <= 400) {
      return 4; // High Footprint
    } else {
      return 2; // Very High Footprint
    }
  }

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
  // 🎯 ADD ECO POINTS TO CITIZEN FOR CARBON FOOTPRINT
  // ============================================================
  Future<bool> addCarbonFootprintPoints({
    required String citizenEmail,
    required double carbonFootprint,
  }) async {
    try {
      print('🎯 Starting to add carbon footprint points for: $citizenEmail');
      print(
        '📊 Carbon Footprint: ${carbonFootprint.toStringAsFixed(1)} kg CO₂',
      );

      if (citizenEmail.isEmpty) {
        print('❌ Citizen email is empty');
        return false;
      }

      // Calculate points based on footprint
      int pointsToAdd = calculatePointsFromFootprint(carbonFootprint);
      print('🏆 Points to award: $pointsToAdd points');

      // 1️⃣ Update ecoPoints in citizens collection
      print('📝 Step 1: Updating citizens collection...');
      final citizenRef = _firestore.collection('citizens').doc(citizenEmail);
      final citizenDoc = await citizenRef.get();

      if (citizenDoc.exists) {
        await citizenRef.update({
          'ecoPoints': FieldValue.increment(pointsToAdd),
        });
        print('✅ Added $pointsToAdd points to citizens collection');
      } else {
        print('⚠️ Citizen document does not exist: $citizenEmail');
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

        // Update ecoPoints, reduceFootprint in pointsBreakdown, and current week
        await progressRef.update({
          'ecoPoints': FieldValue.increment(pointsToAdd),
          'pointsBreakdown.reduceFootprint': FieldValue.increment(pointsToAdd),
          'weeklyPoints.$weekField': FieldValue.increment(pointsToAdd),
        });
        print(
          '✅ Added $pointsToAdd points to: ecoPoints, reduceFootprint, and $weekField',
        );
      } else {
        print('📝 CitizenProgress document does not exist, creating new...');

        int currentWeek = _getCurrentWeekNumber();

        await progressRef.set({
          'email': citizenEmail,
          'fullName': '', // Will be updated later
          'ecoPoints': pointsToAdd,
          'pointsBreakdown': {
            'complaints': 0,
            'cleanupActions': 0,
            'reduceFootprint': pointsToAdd,
            'shareAwareness': 0,
          },
          'weeklyPoints': {
            'week1': currentWeek == 1 ? pointsToAdd : 0,
            'week2': currentWeek == 2 ? pointsToAdd : 0,
            'week3': currentWeek == 3 ? pointsToAdd : 0,
            'week4': currentWeek == 4 ? pointsToAdd : 0,
          },
        });
        print(
          '✅ Created new citizenProgress document with $pointsToAdd points',
        );
      }

      print(
        '🎉 Successfully added $pointsToAdd eco points for carbon footprint!',
      );
      return true;
    } catch (e, stackTrace) {
      print('❌ Error adding carbon footprint points: $e');
      print('📍 Stack trace: $stackTrace');
      return false;
    }
  }

  // ============================================================
  // 📊 GET POINTS DESCRIPTION
  // ============================================================
  String getPointsDescription(double totalFootprint) {
    int points = calculatePointsFromFootprint(totalFootprint);
    if (points >= 15) {
      return '🌟 Outstanding! +$points Eco Points';
    } else if (points >= 12) {
      return '🎉 Excellent! +$points Eco Points';
    } else if (points >= 10) {
      return '👍 Great! +$points Eco Points';
    } else if (points >= 8) {
      return '✅ Good! +$points Eco Points';
    } else if (points >= 6) {
      return '👌 Nice! +$points Eco Points';
    } else if (points >= 4) {
      return '💪 Keep Going! +$points Eco Points';
    } else {
      return '🌱 Start Small! +$points Eco Points';
    }
  }

  // ============================================================
  // 📈 GET IMPROVEMENT MESSAGE
  // ============================================================
  String getImprovementMessage(double totalFootprint) {
    if (totalFootprint <= 100) {
      return 'Amazing! You\'re an eco champion! 🏆';
    } else if (totalFootprint <= 150) {
      return 'Great work! Keep maintaining this lifestyle! 🌟';
    } else if (totalFootprint <= 200) {
      return 'Good job! Small improvements can help even more! 💚';
    } else if (totalFootprint <= 250) {
      return 'You\'re doing okay. Try reducing travel emissions! 🚗';
    } else if (totalFootprint <= 300) {
      return 'Consider using public transport more often! 🚌';
    } else if (totalFootprint <= 400) {
      return 'Try reducing electricity usage and travel! ⚡';
    } else {
      return 'Let\'s work together to reduce your footprint! 🌍';
    }
  }
}
