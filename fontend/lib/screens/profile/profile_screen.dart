// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/api_service.dart';
import 'edit_profile_screen.dart';
import 'package:logging/logging.dart';

// Initialize logger
final _log = Logger('ProfileScreen');

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;

  // Get profile image path
  String get _profileImagePath {
    if (_userProfile != null && _userProfile!['profilePhoto'] != null) {
      final photo = _userProfile!['profilePhoto'];
      // Check if it's a server image or local asset
      if (photo.startsWith('http') || photo == 'default.jpg') {
        // It's a server image, use the full URL
        return '${ApiService.baseUrl.replaceAll('/api', '')}/uploads/$photo';
      }
      // Otherwise use default profile image
      return 'assets/default_profile.png';
    }
    // Default to a specific profile image
    return 'assets/default_profile.png';
  }

  // Check if image is from server
  bool get _isServerImage {
    return _userProfile != null &&
        _userProfile!['profilePhoto'] != null &&
        (_userProfile!['profilePhoto'].startsWith('http') ||
            _userProfile!['profilePhoto'] == 'default.jpg');
  }

  @override
  void initState() {
    super.initState();
    loadUserProfile();
  }

  // Make this method public so it can be called from MainNavigationScreen
  Future<void> loadUserProfile() async {
    final result = await _apiService.getUserProfile();
    setState(() {
      _userProfile = result['success'] ? result['data']['user'] : null;
      _isLoading = false;
    });

    if (!result['success']) {
      if (!mounted) return;
      Fluttertoast.showToast(
        msg: result['message'] ?? 'Failed to load profile',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  Future<void> _logout() async {
    await _apiService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  // Build profile image widget
  Widget _buildProfileImage() {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Theme.of(context).primaryColor, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipOval(
            child: _isServerImage
                ? Image.network(
                    _profileImagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      _log.severe('Error loading image', error, stackTrace);
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.grey,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  )
                : Image.asset(
                    _profileImagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
          ),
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
            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }

  // Build profile info row
  Widget _buildProfileInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('My Profile'),
      //   backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userProfile == null
          ? const Center(child: Text('Failed to load profile'))
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Center(child: _buildProfileImage()),
                    const SizedBox(height: 16),
                    Text(
                      _userProfile!['name'],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _userProfile!['email'],
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildProfileInfoRow(
                              Icons.person,
                              'Name',
                              _userProfile!['name'],
                            ),
                            const Divider(),
                            _buildProfileInfoRow(
                              Icons.email,
                              'Email',
                              _userProfile!['email'],
                            ),
                            if (_userProfile!.containsKey('gender') &&
                                _userProfile!['gender'] != null) ...[
                              const Divider(),
                              _buildProfileInfoRow(
                                Icons.people,
                                'Gender',
                                _userProfile!['gender'],
                              ),
                            ],
                            if (_userProfile!.containsKey('occupation') &&
                                _userProfile!['occupation'] != null) ...[
                              const Divider(),
                              _buildProfileInfoRow(
                                Icons.work,
                                'Occupation',
                                _userProfile!['occupation'],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _navigateToEditProfile() async {
    if (_userProfile == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(userProfile: _userProfile!),
      ),
    );

    // If edit was successful, reload the profile
    if (result == true) {
      loadUserProfile();
      // Remove code that tries to refresh MainNavigationScreen
    }
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _navigateToEditProfile,
          icon: const Icon(Icons.edit),
          label: const Text('Edit Profile'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            minimumSize: const Size(double.infinity, 0),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: loadUserProfile,
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh Profile'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            minimumSize: const Size(double.infinity, 0),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            minimumSize: const Size(double.infinity, 0),
          ),
        ),
      ],
    );
  }
}
