import 'dart:developer';
import 'dart:io';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ecotrack/controller/userprofilecontroller.dart';
import 'package:ecotrack/model/usernamemodel.dart';
import 'package:ecotrack/model/userprofilemodel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class EditProfilePage extends StatefulWidget {
  final Usernamemodel usernamemodelObj;

  const EditProfilePage({super.key, required this.usernamemodelObj});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late Future<DocumentSnapshot<Map<String, dynamic>>> _profileDataFuture;

  String _initialCreatedAt = '';
  String _initialStatus = 'Active';
  String _initialVerifiedComplaints = '0';
  String _profilePicUrl = '';

  bool _isDataLoaded = false;
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController dobController;
  late TextEditingController address1Controller;
  late TextEditingController address2Controller;
  late TextEditingController postalCodeController;
  late TextEditingController languageController;

  bool allowEcoReminders = true;
  String selectedGender = 'Other';
  String selectedCountryCode = '+91';
  String selectedZone = 'Zone A';

  @override
  void initState() {
    super.initState();
    _profileDataFuture = Userprofilemodel().getCitizenData(
      widget.usernamemodelObj.email ?? '',
    );

    nameController = TextEditingController(
      text: widget.usernamemodelObj.username ?? '',
    );
    emailController = TextEditingController(
      text: widget.usernamemodelObj.email ?? '',
    );
    phoneController = TextEditingController(text: '');
    dobController = TextEditingController(text: '');
    address1Controller = TextEditingController(text: '');
    address2Controller = TextEditingController(text: '');
    postalCodeController = TextEditingController(text: '');
    languageController = TextEditingController(text: 'English');
  }

  void _populateFields(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    if (_isDataLoaded) return;
    if (!snapshot.exists) return;

    final data = snapshot.data()!;

    String dobString = '';
    if (data['dob'] is Timestamp) {
      dobString = DateFormat('dd-MM-yyyy').format(data['dob'].toDate());
    } else if (data['dob'] is String) {
      dobString = data['dob'];
    }

    _initialCreatedAt = data['createdAt'] ?? '';
    _initialStatus = data['status'] ?? 'Active';
    _initialVerifiedComplaints = data['verifiedComplaints'] ?? '0';
    _profilePicUrl = data['profilePic'] ?? '';

    String fullPhoneNumber = data['phone'] ?? '';
    String phoneNumberOnly = fullPhoneNumber;

    if (fullPhoneNumber.startsWith('+91')) {
      selectedCountryCode = '+91';
      phoneNumberOnly = fullPhoneNumber.substring(3).trim();
    } else if (fullPhoneNumber.startsWith('+1')) {
      selectedCountryCode = '+1';
      phoneNumberOnly = fullPhoneNumber.substring(2).trim();
    } else if (fullPhoneNumber.startsWith('+44')) {
      selectedCountryCode = '+44';
      phoneNumberOnly = fullPhoneNumber.substring(3).trim();
    } else if (fullPhoneNumber.startsWith('+61')) {
      selectedCountryCode = '+61';
      phoneNumberOnly = fullPhoneNumber.substring(3).trim();
    }

    nameController.text = data['fullName'] ?? '';
    phoneController.text = phoneNumberOnly;
    address1Controller.text = data['address1'] ?? data['address'] ?? '';
    address2Controller.text = data['address2'] ?? '';
    postalCodeController.text = data['pincode'] ?? '';
    selectedGender = data['gender'] ?? 'Other';
    selectedZone = data['city'] ?? 'Zone A';
    dobController.text = dobString;
    allowEcoReminders =
        data['allowReminders'] is bool ? data['allowReminders'] : true;

    _isDataLoaded = true;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
        log('Image selected: ${pickedFile.path}');
      }
    } catch (e) {
      log('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error selecting image: $e')));
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Choose Profile Photo',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A67E).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Color(0xFF00A67E),
                    ),
                  ),
                  title: const Text('Camera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A67E).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.photo_library,
                      color: Color(0xFF00A67E),
                    ),
                  ),
                  title: const Text('Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (_profilePicUrl.isNotEmpty || _selectedImage != null)
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.delete, color: Colors.red),
                    ),
                    title: const Text('Remove Photo'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _selectedImage = null;
                        _profilePicUrl = '';
                      });
                    },
                  ),
              ],
            ),
          ),
    );
  }

  Future<String> _uploadImageToStorage(File imageFile) async {
    try {
      // Check Firebase Auth
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      log('User authenticated: ${user.email}');

      // Check file
      if (!await imageFile.exists()) {
        throw Exception('Image file not found');
      }

      final fileSize = await imageFile.length();
      log('File size: ${fileSize / 1024} KB');

      if (fileSize > 5 * 1024 * 1024) {
        throw Exception('Image too large. Please select a smaller image');
      }

      // Get Firebase Storage bucket
      final storage = FirebaseStorage.instance;
      log('Storage bucket: ${storage.bucket}');

      if (storage.bucket == null || storage.bucket!.isEmpty) {
        throw Exception(
          'Firebase Storage not configured. Please check Firebase Console',
        );
      }

      // Create unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'profile_${user.uid}_$timestamp.jpg';

      log('Uploading to: profile_pictures/$fileName');

      // Create reference
      final ref = storage.ref().child('profile_pictures/$fileName');

      // Upload with progress tracking
      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'uploadedBy': user.email ?? 'unknown',
            'timestamp': timestamp.toString(),
          },
        ),
      );

      // Listen to state changes
      uploadTask.snapshotEvents.listen(
        (snapshot) {
          final progress =
              (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
          log('Upload progress: ${progress.toStringAsFixed(1)}%');
        },
        onError: (error) {
          log('Upload stream error: $error');
        },
      );

      // Wait for completion with timeout
      try {
        final snapshot = await uploadTask.timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Upload timeout after 30 seconds');
          },
        );

        log('Upload state: ${snapshot.state}');

        if (snapshot.state != TaskState.success) {
          throw Exception('Upload failed with state: ${snapshot.state}');
        }

        // Get download URL
        final url = await ref.getDownloadURL();
        log('Download URL obtained: $url');

        return url;
      } on TimeoutException {
        uploadTask.cancel();
        throw Exception(
          'Upload timed out. Please check your internet connection',
        );
      }
    } on FirebaseAuthException catch (e) {
      log('Auth error: ${e.code}');
      throw Exception('Authentication error: ${e.message}');
    } on FirebaseException catch (e) {
      log('Firebase error code: ${e.code}');
      log('Firebase error message: ${e.message}');

      if (e.code == 'storage/unauthorized') {
        throw Exception(
          'Storage permission denied. Please check Firebase rules',
        );
      } else if (e.code == 'storage/canceled' ||
          e.code == 'storage/cancelled') {
        throw Exception('Upload was cancelled');
      } else if (e.code == 'storage/unknown') {
        throw Exception(
          'Storage not configured. Please enable Firebase Storage in console',
        );
      } else if (e.code == 'storage/object-not-found') {
        throw Exception('Storage bucket not found');
      } else {
        throw Exception('Storage error: ${e.message ?? e.code}');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e, stack) {
      log('Upload error: $e');
      log('Stack trace: $stack');
      throw Exception('Upload failed: ${e.toString()}');
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    postalCodeController.dispose();
    languageController.dispose();
    super.dispose();
  }

  Future<void> _saveProfileChanges() async {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name')),
      );
      return;
    }

    if (phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number')),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      String cleanPhoneNumber = phoneController.text.trim();

      if (cleanPhoneNumber.startsWith('+91')) {
        cleanPhoneNumber = cleanPhoneNumber.substring(3);
      } else if (cleanPhoneNumber.startsWith('+1')) {
        cleanPhoneNumber = cleanPhoneNumber.substring(2);
      } else if (cleanPhoneNumber.startsWith('+44')) {
        cleanPhoneNumber = cleanPhoneNumber.substring(3);
      } else if (cleanPhoneNumber.startsWith('+61')) {
        cleanPhoneNumber = cleanPhoneNumber.substring(3);
      }

      String fullPhoneNumber = selectedCountryCode + cleanPhoneNumber;

      String profilePicUrl = _profilePicUrl;
      if (_selectedImage != null) {
        log('Uploading new image...');
        profilePicUrl = await _uploadImageToStorage(_selectedImage!);
        log('Upload complete: $profilePicUrl');
      }

      Userprofilecontroller userprofilecontrollerObj = Userprofilecontroller(
        pincode: postalCodeController.text.trim(),
        dob: dobController.text.trim(),
        gender: selectedGender,
        fcmToken: "",
        createdAt: _initialCreatedAt,
        status: _initialStatus,
        verifiedComplaints: _initialVerifiedComplaints,
        role: widget.usernamemodelObj.role ?? "Citizen",
        city: selectedZone,
        address: address1Controller.text.trim(),
        profilePic: profilePicUrl,
        passwordHash: "",
        phone: fullPhoneNumber,
        email: widget.usernamemodelObj.email ?? '',
        fullName: nameController.text.trim(),
        lastLogin: Timestamp.now().toString(),
      );

      log('Saving to Firestore...');
      Userprofilemodel().addCitizenData(
        userprofilecontrollerObj.getUserProfileMap(),
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        widget.usernamemodelObj.username = nameController.text.trim();
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      log('Error: $e');
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: SafeArea(
        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: _profileDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00A67E)),
              );
            }

            if (snapshot.hasError ||
                !snapshot.hasData ||
                !snapshot.data!.exists) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading data',
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                  ],
                ),
              );
            }

            if (snapshot.data!.exists && !_isDataLoaded) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _populateFields(snapshot.data!);
                });
              });
            }

            return Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildProfilePhotoSection(),
                        const SizedBox(height: 24),
                        _buildSectionCard(
                          icon: Icons.person_outline,
                          title: 'Personal Information',
                          children: [
                            _buildTextField('Full Name', nameController),
                            const SizedBox(height: 16),
                            _buildTextField(
                              'Email',
                              emailController,
                              enabled: false,
                            ),
                            const SizedBox(height: 16),
                            _buildPhoneField(),
                            const SizedBox(height: 16),
                            _buildDateField('Date of Birth', dobController),
                            const SizedBox(height: 16),
                            _buildDropdownField(
                              'Gender',
                              selectedGender,
                              const ['Male', 'Female', 'Other'],
                              (val) => setState(() => selectedGender = val!),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildSectionCard(
                          icon: Icons.location_on_outlined,
                          title: 'Address',
                          children: [
                            _buildTextField(
                              'Address Line 1',
                              address1Controller,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              'Address Line 2',
                              address2Controller,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildDropdownField(
                                    'City',
                                    selectedZone,
                                    const ['Zone A', 'Zone B', 'Zone C'],
                                    (val) =>
                                        setState(() => selectedZone = val!),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    'Pincode',
                                    postalCodeController,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildSaveButton(),
                        const SizedBox(height: 12),
                        _buildCancelButton(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.arrow_back, size: 20),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Edit Profile',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          GestureDetector(
            onTap: _saveProfileChanges,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00A67E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePhotoSection() {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child:
                  _selectedImage != null
                      ? Image.file(_selectedImage!, fit: BoxFit.cover)
                      : _profilePicUrl.isNotEmpty
                      ? Image.network(
                        _profilePicUrl,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => Container(
                              color: const Color(0xFF00A67E).withOpacity(0.2),
                              child: const Icon(
                                Icons.person,
                                size: 50,
                                color: Color(0xFF00A67E),
                              ),
                            ),
                      )
                      : Container(
                        color: const Color(0xFF00A67E).withOpacity(0.2),
                        child: const Icon(
                          Icons.person,
                          size: 50,
                          color: Color(0xFF00A67E),
                        ),
                      ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF00A67E),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveProfileChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00A67E),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 20, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Save Changes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: BorderSide(color: Colors.grey[400]!),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Cancel',
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF00A67E), size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled ? Colors.grey[50] : Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF00A67E), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mobile',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: selectedCountryCode,
                underline: const SizedBox(),
                items:
                    ['+91', '+1', '+44', '+61']
                        .map(
                          (code) =>
                              DropdownMenuItem(value: code, child: Text(code)),
                        )
                        .toList(),
                onChanged: (val) => setState(() => selectedCountryCode = val!),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF00A67E),
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: () async {
            DateTime? initialDate;
            try {
              if (controller.text.isNotEmpty) {
                initialDate = DateFormat('dd-MM-yyyy').parse(controller.text);
              }
            } catch (_) {}

            DateTime? picked = await showDatePicker(
              context: context,
              initialDate: initialDate ?? DateTime(2000),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );

            if (picked != null) {
              setState(() {
                controller.text = DateFormat('dd-MM-yyyy').format(picked);
              });
            }
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            hintText: 'Select date',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF00A67E), width: 2),
            ),
            suffixIcon: const Icon(
              Icons.calendar_today,
              size: 18,
              color: Color(0xFF00A67E),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            items:
                items
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
