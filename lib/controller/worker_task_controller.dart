import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../model/task_model.dart';
// import '../model/task_model.dart'; // Uncomment in your actual file

class WorkerTaskController with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Task> _assignedTasks = [];
  bool _isLoading = false;
  String? _workerEmail;

  List<Task> get assignedTasks => _assignedTasks;
  bool get isLoading => _isLoading;
  String? get workerEmail => _workerEmail;

  void setWorkerEmail(String email) {
    if (kDebugMode) {
      print("🔵 WorkerTaskController: Setting worker email to: $email");
    }

    if (_workerEmail != email) {
      _workerEmail = email;
      fetchAssignedTasks();
    }
  }

  void fetchAssignedTasks() {
    if (_workerEmail == null || _workerEmail!.isEmpty) {
      if (kDebugMode) {
        print("❌ Worker email is null/empty. Cannot fetch tasks.");
      }
      _assignedTasks = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    if (kDebugMode) {
      print("🔵 Fetching tasks for worker: $_workerEmail");
    }

    _isLoading = true;
    notifyListeners();

    // ✅ Simple query without orderBy to avoid index issues
    _firestore
        .collection('complaints')
        .where('workerEmail', isEqualTo: _workerEmail)
        .snapshots()
        .listen(
          (snapshot) {
            if (kDebugMode) {
              print(
                "✅ Received ${snapshot.docs.length} documents from Firestore",
              );

              // Debug each document
              for (var doc in snapshot.docs) {
                final data = doc.data();
                print("📄 Task: ${doc.id}");
                print("   workerEmail: ${data['workerEmail']}");
                print("   title: ${data['title']}");
                print("   status: ${data['status']}");
              }
            }

            _assignedTasks =
                snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList();

            // Sort by date (newest first)
            _assignedTasks.sort((a, b) => b.dateTime.compareTo(a.dateTime));

            _isLoading = false;
            notifyListeners();

            if (kDebugMode) {
              print("✅ Successfully loaded ${_assignedTasks.length} tasks");
            }
          },
          onError: (error) {
            if (kDebugMode) {
              print("❌ Error fetching tasks: $error");
            }
            _assignedTasks = [];
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> updateTaskStatus(String taskId, String newStatus) async {
    try {
      if (kDebugMode) {
        print("🔵 Updating task $taskId to status: $newStatus");
      }

      await _firestore.collection('complaints').doc(taskId).update({
        'status': newStatus,
        'resolvedAt':
            newStatus == 'Resolved' ? FieldValue.serverTimestamp() : '',
      });

      if (kDebugMode) {
        print("✅ Task status updated successfully");
      }
    } catch (e) {
      if (kDebugMode) {
        print("❌ Error updating task: $e");
      }
      rethrow;
    }
  }

  void dispose() {
    // Clean up if needed
    super.dispose();
  }
}
