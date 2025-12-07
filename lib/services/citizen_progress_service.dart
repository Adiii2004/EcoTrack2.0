// lib/services/citizen_progress_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class CitizenProgressService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize progress tracking for a new citizen
  Future<bool> initializeCitizenProgress(String email, String fullName) async {
    try {
      // Check if already exists
      DocumentSnapshot doc =
          await _firestore.collection('citizenProgress').doc(email).get();

      if (doc.exists) {
        print('⚠️  Progress already exists for $email');
        return true;
      }

      // Create new progress document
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

      print('✅ Progress tracking initialized for $email');
      return true;
    } catch (e) {
      print('❌ Error initializing progress: $e');
      return false;
    }
  }
}
