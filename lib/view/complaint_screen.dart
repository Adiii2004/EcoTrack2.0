import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecotrack/controller/complaint_controller.dart';
import 'package:ecotrack/model/usernamemodel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

// ******************************************************
// IMPORTS FOR MAP AND LOCATION
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
// ******************************************************

import '../model/complaintmodel.dart';

// Reference design colors
const Color kPrimaryGreen = Color(0xFF4CAF50);
const Color kDarkGreen = Color(0xFF2E7D32);
const Color kLightGreenBG = Color(0xFFE8F5E9);
const Color kCardBG = Colors.white;

class ComplaintCategory {
  final String name;
  final IconData icon;

  const ComplaintCategory(this.name, this.icon);
}

class ComplaintScreen extends StatefulWidget {
  final Usernamemodel? usernamemodelObj;

  const ComplaintScreen({super.key, required this.usernamemodelObj});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final List<ComplaintCategory> categories = const [
    ComplaintCategory('🗑 Garbage Collection', Icons.delete_outline),
    ComplaintCategory('💨 Air Pollution', Icons.air_outlined),
    ComplaintCategory('💧 Water Pollution', Icons.water_drop_outlined),
    ComplaintCategory('🔊 Noise Pollution', Icons.volume_up_outlined),
    ComplaintCategory('📝 Others', Icons.more_horiz),
  ];

  late ComplaintCategory _selectedCategory;
  String _selectedPriority = 'Low';

  // Controllers and State for form inputs
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  File? _selectedImage;
  String? _selectedImageName;

  // Location State
  LatLng _selectedMapLocation = const LatLng(
    18.5204,
    73.8567,
  ); // Default to Pune, India
  String? _currentLocationCoordinates;
  GoogleMapController? _mapController;

  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _selectedCategory = categories.first;

    _titleController.addListener(() => setState(() {}));
    _descriptionController.addListener(() => setState(() {}));
    _addressController.addListener(() => setState(() {}));

    // Initialize marker on startup
    _markers.add(
      Marker(
        markerId: const MarkerId('complaint_location'),
        position: _selectedMapLocation,
      ),
    );
  }

  Future<void> _updateCitizenComplaintCounts(String email) async {
    try {
      // Query the citizens collection to find the document with matching email
      final QuerySnapshot citizenQuery =
          await FirebaseFirestore.instance
              .collection('citizens')
              .where('email', isEqualTo: email)
              .limit(1)
              .get();

      if (citizenQuery.docs.isNotEmpty) {
        // Get the document reference
        final DocumentReference citizenDoc = citizenQuery.docs.first.reference;

        // Get current values
        final data = citizenQuery.docs.first.data() as Map<String, dynamic>;
        final int currentTotal = data['total'] ?? 0;
        final int currentPending = data['pending'] ?? 0;

        // Increment both total and pending by 1
        await citizenDoc.update({
          'total': currentTotal + 1,
          'pending': currentPending + 1,
        });

        log(
          'Updated citizen complaint counts: total=${currentTotal + 1}, pending=${currentPending + 1}',
        );
      } else {
        log('Citizen document not found for email: $email');
      }
    } on FirebaseException catch (e) {
      log('Error updating citizen counts: ${e.message}');
      // Don't throw - we don't want to fail the complaint submission if this fails
    } catch (e) {
      log('Unexpected error updating citizen counts: $e');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _titleController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty &&
        _addressController.text.trim().isNotEmpty &&
        _selectedImage != null &&
        _currentLocationCoordinates != null;
  }

  // --- LOCATION AND STORAGE IMPLEMENTATION AREA ---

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
      final fileName = 'complaint_${user.uid}_$timestamp.jpg';

      log('Uploading to: complaint_pictures/$fileName');

      // Create reference
      final ref = storage.ref().child('complaint_pictures/$fileName');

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

  Future<Map<String, String>> _fetchRealTimeLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception("Location services are disabled.");
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always) {
          throw Exception("Location permissions denied.");
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;
      String fullAddress =
          '${place.street ?? ''}, ${place.locality ?? ''}, ${place.administrativeArea ?? ''}, ${place.postalCode ?? ''}';

      return {
        'coords': '${position.latitude}, ${position.longitude}',
        'address': fullAddress,
      };
    } catch (e) {
      log("Location fetch error: $e");
      throw Exception("Failed to fetch location: ${e.toString()}");
    }
  }

  // Reverse geocode a LatLng position to get address
  Future<String> _getAddressFromLatLng(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String address =
            '${place.street ?? ''}, ${place.locality ?? ''}, ${place.administrativeArea ?? ''}, ${place.postalCode ?? ''}';
        return address;
      } else {
        return 'Address not found';
      }
    } catch (e) {
      log("Geocoding error: $e");
      return 'Unable to fetch address';
    }
  }

  // Moves the map camera and sets the marker
  void _updateMapCamera(LatLng newPosition) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: newPosition, zoom: 15),
      ),
    );
    setState(() {
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('complaint_location'),
          position: newPosition,
        ),
      );
      _selectedMapLocation = newPosition;
      _currentLocationCoordinates =
          '${newPosition.latitude}, ${newPosition.longitude}';
    });
  }

  // Shows the full screen map picker
  void _showFullScreenMapPicker() async {
    final LatLng? selectedLocation = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                FullScreenMapPicker(initialLocation: _selectedMapLocation),
      ),
    );

    if (selectedLocation != null) {
      // 1. Update map and coordinates on the main screen
      _updateMapCamera(selectedLocation);

      // 2. Fetch and set address for the selected location
      String address = await _getAddressFromLatLng(selectedLocation);
      setState(() {
        _addressController.text = address;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Location selected from map!',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            backgroundColor: kPrimaryGreen,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // --- END OF LOCATION AND STORAGE IMPLEMENTATION AREA ---

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source:
            source == ImageSource.camera
                ? ImageSource.camera
                : ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _selectedImageName = image.name;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Photo selected successfully: ${_selectedImageName!}',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              backgroundColor: kPrimaryGreen,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error picking image: ${e.toString()}',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  Widget _buildCard({required String title, required Widget content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: kCardBG,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF424242),
            ),
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildIssueTitleField() {
    return TextField(
      controller: _titleController,
      style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade800),
      decoration: InputDecoration(
        hintText: 'Enter a brief title for your complaint',
        hintStyle: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kPrimaryGreen, width: 1.5),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return TextField(
      controller: _descriptionController,
      maxLines: 4,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: Colors.grey.shade800,
        height: 1.4,
      ),
      decoration: InputDecoration(
        hintText: 'Describe the issue in detail...',
        hintStyle: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kPrimaryGreen, width: 1.5),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ComplaintCategory>(
          value: _selectedCategory,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
          style: GoogleFonts.inter(
            color: Colors.grey.shade800,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          dropdownColor: Colors.white,
          hint: Text(
            'Select complaint category',
            style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 14),
          ),
          items:
              categories.map((ComplaintCategory category) {
                return DropdownMenuItem<ComplaintCategory>(
                  value: category,
                  child: Text(category.name),
                );
              }).toList(),
          onChanged: (ComplaintCategory? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedCategory = newValue;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildPriorityLevel() {
    return Row(
      children:
          ['Low', 'Medium', 'High'].map((priority) {
            bool isSelected = _selectedPriority == priority;
            Color dotColor = const Color(0xFF4CAF50);
            if (priority == 'Medium') dotColor = const Color(0xFFFFA726);
            if (priority == 'High') dotColor = const Color(0xFFEF5350);

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: priority != 'High' ? 8 : 0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedPriority = priority;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? dotColor : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow:
                          isSelected
                              ? [
                                BoxShadow(
                                  color: dotColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                              : [],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: isSelected ? 10 : 8,
                          height: isSelected ? 10 : 8,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: GoogleFonts.inter(
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: Colors.grey.shade800,
                            fontSize: 13,
                          ),
                          child: Text(priority),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildUploadEvidence() {
    bool hasImage = _selectedImage != null;

    void showImageSourceModal() {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Upload Evidence',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kDarkGreen,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kPrimaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: kPrimaryGreen,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    'Take Photo',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  subtitle: Text(
                    'Open camera to take a picture',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kPrimaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.photo_library,
                      color: kPrimaryGreen,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    'Choose from Gallery',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  subtitle: Text(
                    'Select photo from your gallery',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      );
    }

    return InkWell(
      onTap: showImageSourceModal,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 36),
        decoration: BoxDecoration(
          color:
              hasImage
                  ? kPrimaryGreen.withOpacity(0.1)
                  : const Color(0xFFF1F8F4),
          border: Border.all(
            color: hasImage ? kPrimaryGreen : kPrimaryGreen.withOpacity(0.6),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kPrimaryGreen.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasImage
                    ? Icons.check_circle_outline
                    : Icons.cloud_upload_outlined,
                size: 36,
                color: kPrimaryGreen,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hasImage ? 'Photo uploaded!' : 'Tap to upload photo',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: kDarkGreen,
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                hasImage
                    ? _selectedImageName ?? 'Tap to change photo'
                    : 'Take a picture or choose from gallery',
                style: GoogleFonts.inter(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Location Section - FINALIZED WITH REAL-TIME LOCATION LOGIC
  Widget _buildLocationSection() {
    // Async function to handle getting current location
    void getCurrentLocation() async {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Fetching current location...',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.blue,
          duration: const Duration(seconds: 2),
        ),
      );

      try {
        final fetchedData = await _fetchRealTimeLocation();

        final LatLng newPosition = LatLng(
          double.parse(fetchedData['coords']!.split(',')[0].trim()),
          double.parse(fetchedData['coords']!.split(',')[1].trim()),
        );

        setState(() {
          _updateMapCamera(newPosition); // Move map to new location
          _addressController.text =
              fetchedData['address']!; // Update text field with fetched address
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Current location updated!',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              backgroundColor: kPrimaryGreen,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        log("Location fetch error: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to fetch location: Check permissions and GPS.',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. MAP VIEW (Directly integrated)
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(
                target: _selectedMapLocation,
                zoom: 11,
              ),
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
              },
              onTap: (LatLng position) async {
                // When user taps on map, pin and get address
                _updateMapCamera(position);

                // Fetch address for tapped location
                String address = await _getAddressFromLatLng(position);

                setState(() {
                  _addressController.text = address;
                });

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Location pinned: ${address.split(',').first}',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: Colors.blueGrey,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              markers: _markers,
              myLocationButtonEnabled: false, // Use custom buttons below
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 2. ADDRESS TEXT FIELD
        Text(
          'Address Details',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF424242),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _addressController,
          maxLines: 2,
          style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade800),
          decoration: InputDecoration(
            hintText: 'Tap on map or use buttons to set location...',
            hintStyle: GoogleFonts.inter(
              color: Colors.grey.shade400,
              fontSize: 14,
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.all(16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: kPrimaryGreen, width: 1.5),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),

        const SizedBox(height: 12),

        // 3. LOCATION BUTTONS
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: getCurrentLocation, // Fetch current location
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: kPrimaryGreen, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  backgroundColor: Colors.white,
                ),
                icon: const Icon(
                  Icons.my_location,
                  size: 18,
                  color: kPrimaryGreen,
                ),
                label: Text(
                  'Current\nLocation',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kDarkGreen,
                    height: 1.2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showFullScreenMapPicker, // Open full screen picker
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: kPrimaryGreen, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  backgroundColor: Colors.white,
                ),
                icon: const Icon(
                  Icons.map_outlined,
                  size: 18,
                  color: kPrimaryGreen,
                ),
                label: Text(
                  'Pick on\nMap',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kDarkGreen,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightGreenBG,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimaryGreen),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'File a Complaint',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: kDarkGreen,
          ),
        ),
        centerTitle: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFF1F8F4), Color(0xFFE8F5E9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCard(
                title: 'Issue Title',
                content: _buildIssueTitleField(),
              ),
              _buildCard(
                title: 'Description',
                content: _buildDescriptionField(),
              ),
              _buildCard(title: 'Category', content: _buildCategoryDropdown()),
              _buildCard(
                title: 'Priority Level',
                content: _buildPriorityLevel(),
              ),
              _buildCard(
                title: 'Upload Evidence',
                content: _buildUploadEvidence(),
              ),
              _buildCard(
                title: 'Location Details',
                content: _buildLocationSection(),
              ),
              const SizedBox(height: 100), // Space for bottom buttons
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Submit Button with Gradient (Enabled when form is valid)
            SizedBox(
              width: double.infinity,
              child:
                  _isFormValid
                      ? Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: kPrimaryGreen.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final snackBar = SnackBar(
                              content: Text(
                                'Submitting complaint...',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: Colors.blue,
                              duration: const Duration(minutes: 5),
                            );
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(snackBar);

                            String imageUrl = 'No image uploaded';

                            try {
                              // 1. Upload image and get URL (if any)
                              if (_selectedImage != null) {
                                imageUrl = await _uploadImageToStorage(
                                  _selectedImage!,
                                );
                              }

                              // 2. Prepare Complaint Controller
                              final String currentTimestamp =
                                  Timestamp.now().toDate().toIso8601String();

                              // NEW CODE - USE THIS
                              ComplaintController complaintControllerObj =
                                  ComplaintController.create(
                                    name:
                                        widget.usernamemodelObj?.username ?? '',
                                    id: null,
                                    title: _titleController.text.trim(),
                                    address: _addressController.text.trim(),
                                    email:
                                        widget.usernamemodelObj?.email ??
                                        'anonymous@ecotrack.com',
                                    filedBy:
                                        widget.usernamemodelObj?.email ??
                                        'anonymous@ecotrack.com',
                                    category: _selectedCategory.name,
                                    description:
                                        _descriptionController.text.trim(),
                                    priority: _selectedPriority,
                                    imageUrl: imageUrl,
                                    location: _currentLocationCoordinates!,
                                    status: "Pending",
                                    adminRemarks: "",
                                    resolvedAt: "",
                                    assignedAt: "",
                                    assignedWorker: "Unassigned",
                                    date: DateFormat(
                                      'dd-MM-yyyy',
                                    ).format(DateTime.now()),
                                  );

                              // 3. Save to Firestore (Model handles ID embedding)
                              await Complaintmodel().addComplaintData(
                                complaintControllerObj.getComplaintMap(),
                              );

                              // 4. *** UPDATE CITIZEN'S TOTAL AND PENDING COUNTS ***
                              final String userEmail =
                                  widget.usernamemodelObj?.email ?? '';
                              if (userEmail.isNotEmpty &&
                                  userEmail != 'anonymous@ecotrack.com') {
                                await _updateCitizenComplaintCounts(userEmail);
                              }

                              // Success Feedback
                              if (mounted) {
                                ScaffoldMessenger.of(
                                  context,
                                ).removeCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Complaint Submitted Successfully!',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    backgroundColor: kPrimaryGreen,
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                );
                                Navigator.of(context).pop();
                              }
                            } on FirebaseException catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(
                                  context,
                                ).removeCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Submission failed (DB Error): ${e.message}',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(
                                  context,
                                ).removeCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'An unexpected error occurred: ${e.toString()}',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 20,
                          ),
                          label: Text(
                            'Submit Complaint',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                      : OutlinedButton.icon(
                        // DISABLED BUTTON
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please fill all required fields (title, description, address, image, location).',
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(
                            color: Colors.grey.shade400,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          backgroundColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                        ),
                        icon: Icon(
                          Icons.send,
                          color: Colors.grey.shade500,
                          size: 20,
                        ),
                        label: Text(
                          'Submit Complaint',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
            ),
            const SizedBox(height: 12),
            // Cancel Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: kPrimaryGreen, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  backgroundColor: Colors.transparent,
                ),
                icon: const Icon(Icons.close, color: kDarkGreen, size: 20),
                label: Text(
                  'Cancel',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kDarkGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// FULL SCREEN MAP PICKER WIDGET
class FullScreenMapPicker extends StatefulWidget {
  final LatLng initialLocation;

  const FullScreenMapPicker({super.key, required this.initialLocation});

  @override
  State<FullScreenMapPicker> createState() => _FullScreenMapPickerState();
}

class _FullScreenMapPickerState extends State<FullScreenMapPicker> {
  late LatLng _selectedLocation;
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    _markers.add(
      Marker(
        markerId: const MarkerId('selected_location'),
        position: _selectedLocation,
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _updateLocation(LatLng newLocation) {
    setState(() {
      _selectedLocation = newLocation;
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: newLocation,
        ),
      );
    });
    // Center map on new pin location
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: newLocation, zoom: 15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Pick Location on Map',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: _selectedLocation,
              zoom: 15,
            ),
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
            },
            onTap: (LatLng position) {
              _updateLocation(position);
            },
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: kPrimaryGreen.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  // Return the selected location coordinates to the previous screen
                  Navigator.of(context).pop(_selectedLocation);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 24,
                ),
                label: Text(
                  'Confirm Location',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
