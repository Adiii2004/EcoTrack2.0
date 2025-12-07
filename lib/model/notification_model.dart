// 📦 MODEL - notification_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationModel {
  final String id;
  final String userId; // citizen email or worker email
  final String title;
  final String description;
  final String status; // "Assigned", "In Progress", "Resolved"
  final bool isUnread;
  final Timestamp timestamp;
  final String? complaintId; // Optional - linked complaint ID

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.status,
    required this.isUnread,
    required this.timestamp,
    this.complaintId,
  });

  // Firestore से data fetch करने के लिए
  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? 'Notification',
      description: data['description'] ?? '',
      status: data['status'] ?? 'Open',
      isUnread: data['isUnread'] ?? true,
      timestamp: data['timestamp'] ?? Timestamp.now(),
      complaintId: data['complaintId'],
    );
  }

  // Firestore में save करने के लिए
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'status': status,
      'isUnread': isUnread,
      'timestamp': timestamp,
      'complaintId': complaintId,
    };
  }

  // UI के लिए helper methods
  Color getStatusColor() {
    switch (status) {
      case 'Assigned':
        return Colors.orange;
      case 'In Progress':
        return Colors.blue;
      case 'Resolved':
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  IconData getStatusIcon() {
    switch (status) {
      case 'Assigned':
        return Icons.access_time;
      case 'In Progress':
        return Icons.hourglass_empty;
      case 'Resolved':
        return Icons.check_circle;
      default:
        return Icons.error_outline;
    }
  }

  Color getIconBackground() {
    switch (status) {
      case 'Assigned':
        return Colors.orange.shade50;
      case 'In Progress':
        return Colors.blue.shade50;
      case 'Resolved':
        return Colors.green.shade50;
      default:
        return Colors.red.shade50;
    }
  }

  Color getIconColor() {
    switch (status) {
      case 'Assigned':
        return Colors.orange.shade700;
      case 'In Progress':
        return Colors.blue.shade700;
      case 'Resolved':
        return Colors.green.shade700;
      default:
        return Colors.red.shade700;
    }
  }

  String getFormattedDate() {
    DateTime dateTime = timestamp.toDate();
    String day = dateTime.day.toString();
    String month = _getMonthName(dateTime.month);
    String hour =
        dateTime.hour > 12
            ? (dateTime.hour - 12).toString()
            : dateTime.hour.toString();
    String minute = dateTime.minute.toString().padLeft(2, '0');
    String period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$day $month, $hour:$minute $period';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
