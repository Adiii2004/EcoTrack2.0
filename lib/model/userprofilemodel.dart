import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

class Userprofilemodel {
  FirebaseFirestore firebaseFirestoreObj = FirebaseFirestore.instance;

  void addCitizenData(Map<String, dynamic> citizenDataMap) async {
    // This method saves user profile data using email as the document ID.
    await firebaseFirestoreObj
        .collection('citizens')
        .doc(citizenDataMap['email'])
        .set(citizenDataMap);

    log('Firestore: Attempted to add citizens data.');
  }

  // Primary method for fetching user data for the profile screen
  Future<DocumentSnapshot<Map<String, dynamic>>> getCitizenData(
    String email,
  ) async {
    // Fetch data using the provided email as the Document ID
    DocumentSnapshot<Map<String, dynamic>> obj =
        await firebaseFirestoreObj.collection('citizens').doc(email).get();
    
    // Log the fetched data for debugging
    log('Fetched user profile data for $email: ${obj.data()}');
    
    return obj;
  }

  // Helper method to fetch and print citizen data for debugging.
  Future<void> debugPrintCitizenData(String email) async {
    final snapshot = await firebaseFirestoreObj.collection('citizens').doc(email).get();
    log('Debug Print Citizen Data for $email: ${snapshot.data().toString()}');
  }
}