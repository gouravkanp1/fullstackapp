import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';

class RegisterStep3Screen extends StatefulWidget {
  final String name;
  final String email;
  final String password;
  final String occupation;
  final String gender;

  const RegisterStep3Screen({
    super.key,
    required this.name,
    required this.email,
    required this.password,
    required this.occupation,
    required this.gender,
  });

  @override
  State<RegisterStep3Screen> createState() => _RegisterStep3ScreenState();
}

class _RegisterStep3ScreenState extends State<RegisterStep3Screen> {
  File? _profileImage;
  XFile? _webImage;
  Uint8List? _webImageBytes;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webImage = pickedFile;
            _webImageBytes = bytes;
          });
        } else {
          setState(() {
            _profileImage = File(pickedFile.path);
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error picking image: $e',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  ImageProvider? _getBackgroundImage() {
    if (kIsWeb) {
      if (_webImageBytes != null) {
        return MemoryImage(_webImageBytes!);
      }
    } else {
      if (_profileImage != null) {
        return FileImage(_profileImage!);
      }
    }
    return null;
  }

  Future<void> _register() async {
    setState(() => _isLoading = true);
    try {
      final apiService = ApiService();
      final result = await apiService.register(
        name: widget.name,
        email: widget.email,
        password: widget.password,
        gender: widget.gender,
        occupation: widget.occupation,
        profilePhoto: _profileImage,
        webImage: kIsWeb ? _webImage : null,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (result['success']) {
        Fluttertoast.showToast(
          msg: 'Registration successful! Please login.',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
        Navigator.popUntil(context, ModalRoute.withName('/'));
      } else {
        Fluttertoast.showToast(
          msg: result['message'] ?? 'Registration failed',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      Fluttertoast.showToast(
        msg: 'An unexpected error occurred. Please try again.',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register - Step 3')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _getBackgroundImage(),
                child: _getBackgroundImage() == null ? const Icon(Icons.camera_alt, size: 40) : null,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _register,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Complete Registration'),
            ),
          ],
        ),
      ),
    );
  }
} 