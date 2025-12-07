// lib/model/task_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Task {
  final String id;
  final String title;
  final String location;
  final String status;
  final DateTime dateTime;
  final String imageUrl;
  final String description;
  final String assignedTo;
  final String category;
  final String workerEmail;
  final String filedBy; // Citizen email
  final String priority;
  final Color statusColor;
  final Color statusTextColor;

  Task({
    required this.id,
    required this.title,
    required this.location,
    required this.status,
    required this.dateTime,
    required this.imageUrl,
    required this.description,
    required this.assignedTo,
    required this.category,
    required this.workerEmail,
    required this.filedBy,
    required this.priority,
  }) : statusColor = _getStatusBgColor(status),
       statusTextColor = _getStatusTextColor(status);

  static Color _getStatusBgColor(String status) {
    switch (status) {
      case 'In Progress':
        return const Color(0xFFFFF9C4);
      case 'Pending':
      case 'Assigned':
        return const Color(0xFFFFEBEE);
      case 'Resolved':
      case 'Completed':
        return const Color(0xFFC8E6C9);
      default:
        return Colors.grey.shade100;
    }
  }

  static Color _getStatusTextColor(String status) {
    switch (status) {
      case 'In Progress':
        return const Color(0xFFFFA000);
      case 'Pending':
      case 'Assigned':
        return const Color(0xFFD32F2F);
      case 'Resolved':
      case 'Completed':
        return const Color(0xFF388E3C);
      default:
        return Colors.grey.shade700;
    }
  }

  factory Task.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Date handling
    DateTime resolvedDate;
    final dynamic assignedAtValue = data['assignedAt'];
    final dynamic dateValue = data['date'];

    if (assignedAtValue is Timestamp) {
      resolvedDate = assignedAtValue.toDate();
    } else if (dateValue is Timestamp) {
      resolvedDate = dateValue.toDate();
    } else if (dateValue is String && dateValue.contains('-')) {
      try {
        resolvedDate = DateFormat('dd-MM-yyyy').parse(dateValue);
      } catch (e) {
        resolvedDate = DateTime.now();
      }
    } else {
      resolvedDate = DateTime.now();
    }

    return Task(
      id: doc.id,
      title: data['title'] ?? data['category'] ?? 'New Task',
      location: data['address'] ?? 'Location N/A',
      status: data['status'] ?? 'Pending',
      dateTime: resolvedDate,
      imageUrl: data['imageUrl'] ?? 'https://via.placeholder.com/400x400',
      description: data['description'] ?? 'No description provided.',
      assignedTo: data['assignedWorker'] ?? 'Unassigned',
      category: data['category'] ?? 'General',
      workerEmail: data['workerEmail'] ?? '',
      filedBy: data['filedBy'] ?? data['email'] ?? '',
      priority: data['priority'] ?? 'Medium',
    );
  }
}
