import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/workerprofilecontroller.dart';
import '../model/workermodel.dart';
// import 'worker_dashboard.dart'; // Uncomment if needed

class EditProfileScreen extends StatefulWidget {
  final WorkerModel worker;

  const EditProfileScreen({Key? key, required this.worker}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with TickerProviderStateMixin {
  final WorkerProfileController _controller = WorkerProfileController();

  late AnimationController _controllerAnim;
  late AnimationController _buttonController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late TextEditingController fullNameController;
  late TextEditingController dobController;
  late TextEditingController zoneController;
  late TextEditingController supervisorController;
  late TextEditingController shiftController;
  late TextEditingController address1Controller;
  late TextEditingController address2Controller;
  late TextEditingController cityController;
  late TextEditingController pincodeController;

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing worker data
    fullNameController = TextEditingController(text: widget.worker.fullName);
    dobController = TextEditingController(text: widget.worker.dob);
    zoneController = TextEditingController(text: widget.worker.zone);
    supervisorController = TextEditingController(
      text: widget.worker.supervisor,
    );
    shiftController = TextEditingController(text: widget.worker.shift);
    address1Controller = TextEditingController(
      text: widget.worker.addressLine1,
    );
    address2Controller = TextEditingController(
      text: widget.worker.addressLine2,
    );
    cityController = TextEditingController(text: widget.worker.city);
    pincodeController = TextEditingController(text: widget.worker.pincode);

    _profileImage = widget.worker.profileImageFile;

    _controllerAnim = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controllerAnim, curve: Curves.easeIn));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controllerAnim, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controllerAnim.dispose();
    _buttonController.dispose();
    fullNameController.dispose();
    dobController.dispose();
    zoneController.dispose();
    supervisorController.dispose();
    shiftController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    cityController.dispose();
    pincodeController.dispose();
    super.dispose();
  }

  // --- Image Picker Logic ---

  Future<void> _pickImage(ImageSource sourceType) async {
    Navigator.pop(context);
    XFile? pickedFile = await _picker.pickImage(
      source: sourceType,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Choose Profile Photo',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _buildImageSourceOption(
                    icon: Icons.camera_alt,
                    title: 'Camera',
                    subtitle: 'Take a new photo',
                    color: Colors.blue,
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                  const SizedBox(height: 12),
                  _buildImageSourceOption(
                    icon: Icons.photo_library,
                    title: 'Gallery',
                    subtitle: 'Choose from gallery',
                    color: Colors.purple,
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  // --- UI Builder Methods ---

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Text(
              'Edit Profile',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.green.shade100,
                // Display logic: File -> Network URL -> Placeholder
                backgroundImage:
                    _profileImage != null
                        ? FileImage(_profileImage!)
                        : (widget.worker.profilePhotoUrl != null &&
                            widget.worker.profilePhotoUrl!.isNotEmpty)
                        ? NetworkImage(widget.worker.profilePhotoUrl!)
                        : const NetworkImage(
                              'https://i.pravatar.cc/150?img=1&s=200',
                            )
                            as ImageProvider,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _showImageSourceOptions,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade400, Colors.green.shade600],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.all(14),
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.green.shade500, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalDetails() {
    return _buildGlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(Icons.person, 'Personal Details'),
            const SizedBox(height: 16),
            _buildTextField('Full Name', fullNameController),
            const SizedBox(height: 16),
            _buildTextField('Date of Birth', dobController),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkDetails() {
    return _buildGlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(Icons.work, 'Work Details'),
            const SizedBox(height: 16),
            _buildTextField('Zone', zoneController),
            const SizedBox(height: 16),
            _buildTextField('Supervisor', supervisorController),
            const SizedBox(height: 16),
            _buildTextField('Shift', shiftController),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressInfo() {
    return _buildGlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(Icons.location_on, 'Address Information'),
            const SizedBox(height: 16),
            _buildTextField('Address Line 1', address1Controller),
            const SizedBox(height: 16),
            _buildTextField('Address Line 2', address2Controller),
            const SizedBox(height: 16),
            // The model supports only AddressLine1 and AddressLine2/CityZone,
            // so AddressLine3 field is removed/modified as per Firebase structure.
            Row(
              children: [
                Expanded(child: _buildTextField('City', cityController)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField('Pincode', pincodeController)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _buttonController,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 - (_buttonController.value * 0.05),
              child: GestureDetector(
                onTap:
                    _isSaving
                        ? null
                        : () async {
                          _buttonController.forward().then((_) {
                            _buttonController.reverse();
                          });

                          setState(() {
                            _isSaving = true;
                          });

                          // 1. Create a temporary WorkerModel with new data
                          WorkerModel tempWorker = widget.worker;
                          tempWorker
                            ..fullName = fullNameController.text.trim()
                            ..dob = dobController.text.trim()
                            ..zone = zoneController.text.trim()
                            ..supervisor = supervisorController.text.trim()
                            ..shift = shiftController.text.trim()
                            ..addressLine1 = address1Controller.text.trim()
                            ..addressLine2 = address2Controller.text.trim()
                            ..city = cityController.text.trim()
                            ..pincode = pincodeController.text.trim()
                            ..profileImageFile = _profileImage;

                          // 2. Call the Controller to handle upload and Firestore update
                          bool success = await _controller.updateWorkerProfile(
                            context,
                            tempWorker,
                          );

                          setState(() {
                            _isSaving = false;
                          });

                          // 3. Navigate back on success, passing the potentially updated model
                          if (success) {
                            // Pass the updated model back to the profile screen
                            Navigator.pop(context, tempWorker);
                          }
                        },
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade400, Colors.green.shade600],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.shade400.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child:
                        _isSaving
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : const Text(
                              'Save Changes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildProfileHeader(),
                          const SizedBox(height: 24),
                          _buildPersonalDetails(),
                          _buildWorkDetails(),
                          _buildAddressInfo(),
                          const SizedBox(height: 24),
                          _buildActionButtons(),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
