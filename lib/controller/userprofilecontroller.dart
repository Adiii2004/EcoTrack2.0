import 'dart:developer'; // Added for DateFormat error logging
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Needed for DateFormat

class Userprofilecontroller {
  String fcmToken;
  String createdAt;
  String status;
  String verifiedComplaints;
  String role;
  String city;
  String address;
  String profilePic;
  String passwordHash;
  String phone;
  String email;
  String fullName;
  String lastLogin;
  String gender;
  String pincode;
  String dob; // Remains String, as it comes from TextEditingController

  Userprofilecontroller({
    required this.pincode,
    required this.gender,
    required this.dob,
    required this.fcmToken,
    required this.createdAt,
    required this.status,
    required this.verifiedComplaints,
    required this.role,
    required this.city,
    required this.address,
    required this.profilePic,
    required this.passwordHash,
    required this.phone,
    required this.email,
    required this.fullName,
    required this.lastLogin,
  });

  Map<String, dynamic> getUserProfileMap() {
    // --- FIX: Convert dob String to Timestamp before saving ---
    dynamic dobValue = dob;
    try {
      if (dob.isNotEmpty) {
        // Parse the 'dd-MM-yyyy' string into a DateTime object
        DateTime dobDateTime = DateFormat('dd-MM-yyyy').parse(dob);
        // Convert the DateTime object into a Firestore Timestamp
        dobValue = Timestamp.fromDate(dobDateTime);
      }
    } catch (e) {
      log('Error parsing DOB string "$dob" to Timestamp: $e');
      // If parsing fails, we keep the raw string, though it's not ideal for dates.
    }
    // ---------------------------------------------------------

    return {
      'pincode': pincode,
      'gender': gender,
      'dob': dobValue, // Now sends a Timestamp object to Firestore
      'fcmToken': fcmToken,
      'createdAt': createdAt,
      'status': status,
      'verifiedComplaints': verifiedComplaints,
      'role': role,
      'city': city,
      'address': address,
      'profilePic': profilePic,
      'passwordHash': passwordHash,
      'phone': phone,
      'email': email,
      'fullName': fullName,
      'lastLogin': lastLogin,
    };
  }
}
