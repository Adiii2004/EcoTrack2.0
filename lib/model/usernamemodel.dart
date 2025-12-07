import 'package:cloud_firestore/cloud_firestore.dart';

class Usernamemodel {
  String? phone;
  String? username;
  String? role;
  String? email;
  String? id;
  String createdAt;
  Usernamemodel({
    this.email,
    this.id,
    this.role,
    this.username,
    this.phone,
    required this.createdAt,
  });

  FirebaseFirestore firebaseFirestoreObj = FirebaseFirestore.instance;
}
