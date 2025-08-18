// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import 'package:logging/logging.dart';

// Initialize logger
final _log = Logger('EditProfileScreen');

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userProfile;

  const EditProfileScreen({super.key, required this.userProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  String _selectedGender = '';
  bool _isLoading = false;
  
  // For image picking
  File? _profileImage;
  XFile? _webImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.userProfile['name'] ?? '';
    _occupationController.text = widget.userProfile['occupation'] ?? '';
    _selectedGender = widget.userProfile['gender'] ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _occupationController.dispose();
    super.dispose();
  }

  // Get profile image path
  String get _profileImagePath {
    if (widget.userProfile['profilePhoto'] != null) {
      final photo = widget.userProfile['profilePhoto'];
      // Check if it's a server image or local asset
      if (photo.startsWith('http') || photo == 'default.jpg') {
        // It's a server image, use the full URL
        return '${ApiService.baseUrl.replaceAll('/api', '')}/uploads/$photo';
      }
      // Otherwise use default profile image
      return 'assets/default_profile.png';
    }
    // Default to specific profile image
    return 'assets/default_profile.png';
  }
  
  // Check if image is from server
  bool get _isServerImage {
    return widget.userProfile['profilePhoto'] != null && 
           (widget.userProfile['profilePhoto'].startsWith('http') || 
            widget.userProfile['profilePhoto'] == 'default.jpg');
  }

  Future<void> _pickImage() async {
    try {
      if (kIsWeb) {
        // For web platform
        final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          setState(() {
            _webImage = image;
            _profileImage = null; // Clear mobile image if any
          });
        }
      } else {
        // For mobile platforms
        final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          setState(() {
            _profileImage = File(image.path);
            _webImage = null; // Clear web image if any
          });
        }
      }
    } catch (e, stackTrace) {
      _log.severe('Error picking image', e, stackTrace);
      Fluttertoast.showToast(
        msg: 'Failed to pick image: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  bool get _hasSelectedImage {
    return _profileImage != null || _webImage != null;
  }

  // Get background image for profile picture
  DecorationImage? _getBackgroundImage() {
    if (_hasSelectedImage) {
      // Show selected image
      if (kIsWeb && _webImage != null) {
        return null; // Web image is handled differently in the build method
      } else if (_profileImage != null) {
        return DecorationImage(
          image: FileImage(_profileImage!),
          fit: BoxFit.cover,
        );
      }
    } else if (_isServerImage) {
      // Show existing server image
      return DecorationImage(
        image: NetworkImage(_profileImagePath),
        fit: BoxFit.cover,
        onError: (exception, stackTrace) {
          _log.severe('Error loading image', exception, stackTrace);
        },
      );
    } else {
      // Show existing local asset image
      return DecorationImage(
        image: AssetImage(_profileImagePath),
        fit: BoxFit.cover,
      );
    }
    return null;
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare user data
      final userData = {
        'name': _nameController.text,
        'gender': _selectedGender,
        'occupation': _occupationController.text,
      };

      // Update profile with image if selected
      Map<String, dynamic> result;
      if (_hasSelectedImage) {
        // Update with new image
        if (kIsWeb && _webImage != null) {
          result = await _apiService.updateProfileWithImage(
            userData: userData,
            webImage: _webImage,
          );
        } else if (_profileImage != null) {
          result = await _apiService.updateProfileWithImage(
            userData: userData,
            profilePhoto: _profileImage,
          );
        } else {
          result = await _apiService.updateProfile(userData);
        }
      } else {
        // Update without changing image
        result = await _apiService.updateProfile(userData);
      }

      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;

      if (result['success']) {
        Fluttertoast.showToast(
          msg: 'Profile updated successfully',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        Fluttertoast.showToast(
          msg: result['message'] ?? 'Failed to update profile',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e, stackTrace) {
      setState(() {
        _isLoading = false;
      });
      _log.severe('Error updating profile', e, stackTrace);
      Fluttertoast.showToast(
        msg: 'Error: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Theme.of(context).primaryColor, width: 3),
                              image: _getBackgroundImage(),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: _hasSelectedImage && kIsWeb && _webImage != null
                                ? ClipOval(
                                    child: Image.network(
                                      _webImage!.path,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Icon(Icons.person, size: 60, color: Colors.grey),
                                        );
                                      },
                                    ),
                                  )
                                : !_hasSelectedImage && _isServerImage && _getBackgroundImage() == null
                                    ? ClipOval(
                                        child: Image.network(
                                          _profileImagePath,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: const Icon(Icons.person, size: 60, color: Colors.grey),
                                            );
                                          },
                                        ),
                                      )
                                    : !_hasSelectedImage && !_isServerImage && _getBackgroundImage() == null
                                        ? ClipOval(
                                            child: Image.asset(
                                              _profileImagePath,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return Container(
                                                  color: Colors.grey[300],
                                                  child: const Icon(Icons.person, size: 60, color: Colors.grey),
                                                );
                                              },
                                            ),
                                          )
                                        : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tap to change profile picture',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedGender.isNotEmpty ? _selectedGender : null,
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedGender = value;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select your gender';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _occupationController,
                      decoration: const InputDecoration(
                        labelText: 'Occupation',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.work),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your occupation';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _updateProfile,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        minimumSize: const Size(double.infinity, 0),
                      ),
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}