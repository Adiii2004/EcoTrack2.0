// lib/model/workeralltaskmodel.dart

import 'package:flutter/material.dart';

// ❌ REMOVED: import '../view/worker_dashboard.dart'; // Circular dependency

class UserProfile {
  final String name;
  final String role;
  final String imageUrl;

  UserProfile({required this.name, required this.role, required this.imageUrl});
}

final UserProfile currentUser = UserProfile(
  name: 'Rohit Kumar',
  role: 'Waste Management Worker',
  imageUrl:
      'https://ui-avatars.com/api/?name=Rohit+Kumar&background=4CAF50&color=fff&size=150',
);

// ❌ Local Task class आणि dummyTasks list/function काढली आहे.
