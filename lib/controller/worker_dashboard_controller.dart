// lib/controller/worker_dashboard_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../model/workermodel.dart';

class WorkerDashboardController extends ChangeNotifier {
  WorkerModel? _currentWorker;
  bool _isLoading = false;
  String? _error;

  WorkerModel? get currentWorker => _currentWorker;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // 🔥 Fetch worker stats from Firestore
  Future<void> fetchWorkerStats(String workerEmail) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Query worker by loginEmail field
      final querySnapshot = await FirebaseFirestore.instance
          .collection('workers')
          .where('loginEmail', isEqualTo: workerEmail)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        _currentWorker = WorkerModel.fromFirestore(querySnapshot.docs.first);
        print('✅ Worker stats loaded: '
            'Total=${_currentWorker?.totalComplaints}, '
            'Pending=${_currentWorker?.pendingComplaints}, '
            'Solved=${_currentWorker?.solvedComplaints}');
      } else {
        _error = 'Worker not found';
        print('⚠️ Worker not found with email: $workerEmail');
      }
    } catch (e) {
      _error = 'Error loading worker stats: $e';
      print('❌ Error fetching worker stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔥 Real-time listener for worker stats
  Stream<WorkerModel?> getWorkerStatsStream(String workerEmail) {
    return FirebaseFirestore.instance
        .collection('workers')
        .where('loginEmail', isEqualTo: workerEmail)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        _currentWorker = WorkerModel.fromFirestore(snapshot.docs.first);
        return _currentWorker;
      }
      return null;
    });
  }
}