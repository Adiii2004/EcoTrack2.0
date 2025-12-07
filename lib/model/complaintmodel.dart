import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

class Complaintmodel {
  FirebaseFirestore firebaseFirestoreObj = FirebaseFirestore.instance;

  Future<String> addComplaintData(Map<String, dynamic> complaintMap) async {
    try {
      
      // Use .add() which tells Firestore to generate a unique ID.
      DocumentReference docRef = await firebaseFirestoreObj.collection('complaints').add(complaintMap);

      log('Firestore: Complaint successfully added with ID: ${docRef.id}');
      
      // Return the auto-generated ID
      return docRef.id;

    } on FirebaseException catch (e) {
      log('Firestore Error adding complaint: ${e.message}');
      // Re-throw the exception so the calling UI code can handle it
      rethrow;
    } catch (e) {
      log('General Error adding complaint: $e');
      rethrow;
    }
  }
}