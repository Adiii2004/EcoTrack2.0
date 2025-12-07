// worker_profile_controller.dart

import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import '../model/workermodel.dart';
import '../view/customsnackbar.dart'; // Ensure this path is correct

class WorkerProfileController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final String collectionName = 'workers';

  // 1. Fetch Worker Data from Firestore (Email is now dynamic)
  Future<WorkerModel?> fetchWorkerData(String workerEmail) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection(collectionName).doc(workerEmail).get();

      if (doc.exists) {
        log('Worker data fetched successfully for $workerEmail');
        return WorkerModel.fromFirestore(doc);
      } else {
        log('Worker document not found for $workerEmail');
        return null;
      }
    } catch (e) {
      log('Error fetching worker data: $e');
      return null;
    }
  }

  // 2. Upload Profile Photo to Firebase Storage (Email is now dynamic)
  Future<String?> uploadProfilePhoto(File imageFile, String workerEmail) async {
    try {
      // Path uses the dynamic workerEmail
      String storagePath = 'worker_files/$workerEmail/photo';

      UploadTask uploadTask = _storage
          .ref()
          .child(storagePath)
          .putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      log('Profile photo uploaded successfully. URL: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      log('Error uploading profile photo: $e');
      return null;
    }
  }

  // 3. Update Worker Profile (Data and Photo URL) (Email is now dynamic)
  Future<bool> updateWorkerProfile(
    BuildContext context,
    WorkerModel updatedWorker,
  ) async {
    String? newPhotoUrl = updatedWorker.profilePhotoUrl;

    // Step 1: Upload new image if a file is selected
    if (updatedWorker.profileImageFile != null &&
        updatedWorker.profileImageFile!.path.isNotEmpty) {
      // Pass the worker's email dynamically
      newPhotoUrl = await uploadProfilePhoto(
        updatedWorker.profileImageFile!,
        updatedWorker.email,
      );
      if (newPhotoUrl == null) {
        CustomSnackbar().showCustomSnackbar(
          context,
          "Image upload failed. Try again.",
          bgColor: Colors.red,
        );
        return false;
      }
      updatedWorker.profilePhotoUrl = newPhotoUrl;
    }

    // Step 2: Update Firestore data (Uses the worker's email)
    try {
      await _firestore
          .collection(collectionName)
          .doc(updatedWorker.email)
          .update(updatedWorker.toUpdateMap());

      CustomSnackbar().showCustomSnackbar(
        context,
        "Profile Updated Successfully!",
        bgColor: Colors.green,
      );
      return true;
    } catch (e) {
      log('Error updating profile: $e');
      CustomSnackbar().showCustomSnackbar(
        context,
        "Error updating profile data.",
        bgColor: Colors.red,
      );
      return false;
    }
  }

  Future<void> updateAccountActiveStatus(
    String workerEmail,
    bool status,
    BuildContext context,
  ) async {
    try {
      await _firestore.collection(collectionName).doc(workerEmail).update({
        'accountActive': status,
      });

      CustomSnackbar().showCustomSnackbar(
        context,
        "Status updated to ${status ? 'Active' : 'Inactive'}",
        bgColor: status ? Colors.green : Colors.redAccent,
      );
    } catch (e) {
      log('Error updating account status for $workerEmail: $e');
      CustomSnackbar().showCustomSnackbar(
        context,
        "Failed to update status in Firebase.",
        bgColor: Colors.red,
      );
    }
  }
}
