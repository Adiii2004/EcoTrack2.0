// 🎮 CONTROLLER - notification_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/notification_model.dart';

class NotificationController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // ✅ Real-time stream for notifications (specific user)
  Stream<List<NotificationModel>> getNotificationsStream(String userEmail) {
    return firestore
        .collection('notifications')
        .where('userId', isEqualTo: userEmail)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => NotificationModel.fromFirestore(doc))
              .toList();
        });
  }

  // ✅ Filter notifications by status (CLIENT-SIDE FILTERING)
  Stream<List<NotificationModel>> getFilteredNotificationsStream(
    String userEmail,
    String filter,
  ) {
    if (filter == 'All Notifications') {
      return getNotificationsStream(userEmail);
    }

    // Client-side filtering to avoid composite index requirement
    return firestore
        .collection('notifications')
        .where('userId', isEqualTo: userEmail)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => NotificationModel.fromFirestore(doc))
              .where((notification) => notification.status == filter)
              .toList();
        });
  }

  // ✅ Mark single notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await firestore.collection('notifications').doc(notificationId).update({
        'isUnread': false,
      });
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // ✅ Mark all notifications as read for a user
  Future<void> markAllAsRead(String userEmail) async {
    try {
      QuerySnapshot snapshot =
          await firestore
              .collection('notifications')
              .where('userId', isEqualTo: userEmail)
              .where('isUnread', isEqualTo: true)
              .get();

      WriteBatch batch = firestore.batch();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isUnread': false});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking all as read: $e');
    }
  }

  // ✅ Get unread count
  Stream<int> getUnreadCountStream(String userEmail) {
    return firestore
        .collection('notifications')
        .where('userId', isEqualTo: userEmail)
        .where('isUnread', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ✅ Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await firestore.collection('notifications').doc(notificationId).delete();
    } catch (e) {
      print('Error deleting notification: $e');
    }
  }

  // ✅ Create notification for Citizen (when admin assigns)
  Future<void> createCitizenNotification({
    required String citizenEmail,
    required String complaintId,
    required String workerName,
    required String status,
  }) async {
    try {
      await firestore.collection('notifications').add({
        'userId': citizenEmail,
        'title': 'Complaint Assigned to Worker',
        'description':
            'Your complaint (ID#$complaintId) has been assigned to Worker $workerName for resolution.',
        'status': status,
        'isUnread': true,
        'timestamp': FieldValue.serverTimestamp(),
        'complaintId': complaintId,
      });
    } catch (e) {
      print('Error creating citizen notification: $e');
    }
  }

  // ✅ Create notification for Worker (when admin assigns)
  Future<void> createWorkerNotification({
    required String workerEmail,
    required String complaintId,
    required String address,
    required String category,
    required String status,
  }) async {
    try {
      await firestore.collection('notifications').add({
        'userId': workerEmail,
        'title': 'New Task Assigned',
        'description':
            'Complaint #$complaintId ($category) at $address has been assigned to you.',
        'status': status,
        'isUnread': true,
        'timestamp': FieldValue.serverTimestamp(),
        'complaintId': complaintId,
      });
    } catch (e) {
      print('Error creating worker notification: $e');
    }
  }

  // ✅ Create notification for Citizen (when worker updates status)
  Future<void> createStatusUpdateNotification({
    required String citizenEmail,
    required String complaintId,
    required String newStatus,
  }) async {
    String title = '';
    String description = '';

    if (newStatus == 'In Progress') {
      title = 'Work Started on Your Complaint';
      description =
          'Worker has started working on your complaint (ID#$complaintId). It is now In Progress.';
    } else if (newStatus == 'Resolved') {
      title = 'Complaint Resolved Successfully';
      description =
          'Your complaint (ID#$complaintId) has been resolved successfully by the worker.';
    }

    try {
      await firestore.collection('notifications').add({
        'userId': citizenEmail,
        'title': title,
        'description': description,
        'status': newStatus,
        'isUnread': true,
        'timestamp': FieldValue.serverTimestamp(),
        'complaintId': complaintId,
      });
    } catch (e) {
      print('Error creating status update notification: $e');
    }
  }
}
