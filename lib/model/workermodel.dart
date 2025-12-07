// lib/model/workermodel.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerModel {
  String fullName;
  String email;
  String id;
  String role;
  String dob;
  String zone;
  String supervisor;
  String shift;
  String addressLine1;
  String addressLine2;
  String city;
  String pincode;
  String? profilePhotoUrl;
  bool isAccountActive;

  // 🔥 NEW FIELDS for worker stats
  int totalComplaints;
  int solvedComplaints;
  int pendingComplaints;

  // Transient field for image upload/display
  File? profileImageFile;

  WorkerModel({
    required this.isAccountActive,
    required this.fullName,
    required this.email,
    required this.id,
    required this.role,
    this.dob = 'N/A',
    this.zone = 'N/A',
    this.supervisor = 'N/A',
    this.shift = 'N/A',
    this.addressLine1 = 'N/A',
    this.addressLine2 = 'N/A',
    this.city = 'N/A',
    this.pincode = 'N/A',
    this.profilePhotoUrl,
    this.profileImageFile,
    this.totalComplaints = 0, // 🔥 NEW
    this.solvedComplaints = 0, // 🔥 NEW
    this.pendingComplaints = 0, // 🔥 NEW
  });

  // Factory constructor to create a WorkerModel from a Firestore Document
  factory WorkerModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // 🔥 Parse worker stats with null safety
    int total = 0;
    final dynamic totalValue = data['total'];
    if (totalValue is int) {
      total = totalValue;
    } else if (totalValue is String) {
      total = int.tryParse(totalValue) ?? 0;
    }

    int solved = 0;
    final dynamic solvedValue = data['solve'];
    if (solvedValue is int) {
      solved = solvedValue;
    } else if (solvedValue is String) {
      solved = int.tryParse(solvedValue) ?? 0;
    }

    int pending = 0;
    if (data.containsKey('pending') && data['pending'] != null) {
      final dynamic pendingValue = data['pending'];
      if (pendingValue is int) {
        pending = pendingValue;
      } else if (pendingValue is String) {
        pending = int.tryParse(pendingValue) ?? 0;
      }
    }

    return WorkerModel(
      isAccountActive: data['accountActive'] ?? false,
      fullName: data['fullName'] ?? data['name'] ?? 'Worker Name',
      email: data['email'] ?? doc.id,
      id: data['IdNumber']?.toString() ?? 'N/A',
      role: data['role'] ?? 'Worker',
      dob: data['dob'] ?? 'N/A',
      zone: data['assignedZone'] ?? 'N/A',
      supervisor: data['supervisor'] ?? 'N/A',
      shift: data['shiftTiming'] ?? 'N/A',
      addressLine1: data['address'] ?? 'N/A',
      addressLine2: data['cityZone'] ?? 'N/A',
      city: data['cityZone'] ?? 'N/A',
      pincode: data['pincode'] ?? 'N/A',
      profilePhotoUrl: data['workerPhotoUrl'],
      totalComplaints: total, // 🔥 NEW
      solvedComplaints: solved, // 🔥 NEW
      pendingComplaints: pending, // 🔥 NEW
    );
  }

  // Convert WorkerModel to a map for updating Firestore
  Map<String, dynamic> toUpdateMap() {
    return {
      'fullName': fullName,
      'dob': dob,
      'assignedZone': zone,
      'supervisor': supervisor,
      'shiftTiming': shift,
      'address': addressLine1,
      'cityZone': city,
      'pincode': pincode,
      'workerPhotoUrl': profilePhotoUrl,
      'accountActive': isAccountActive,
      'total': totalComplaints, // 🔥 NEW
      'solve': solvedComplaints, // 🔥 NEW
      'pending': pendingComplaints, // 🔥 NEW
    };
  }
}
