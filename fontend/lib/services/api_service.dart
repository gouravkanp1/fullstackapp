import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logging/logging.dart';

// Initialize logger
final _log = Logger('ApiService');

class ApiService {
  /// Optional override for the entire base URL (including /api).
  /// Set this at runtime if the automatic host detection doesn't work
  /// (for example when the backend is on a different host/port).
  static String? baseUrlOverride;
  // Use localhost for web, 10.0.2.2 for Android emulator, or your machine's IP address
  static String get baseUrl {
    // If an override is set, use it directly.
    if (baseUrlOverride != null && baseUrlOverride!.isNotEmpty) {
      return baseUrlOverride!;
    }

    if (kIsWeb) {
      // Use the page host so web builds work when served from a different
      // dev-port or host (e.g. when running `flutter run -d chrome`).
      // The backend defaults to port 5000; override this by setting
      // `ApiService.baseUrlOverride` at runtime if needed.
      final host = Uri.base.host; // current page host (usually localhost)
      final scheme = Uri.base.scheme.isNotEmpty ? Uri.base.scheme : 'http';
      return '$scheme://$host:5000/api';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000/api'; // Android emulator uses 10.0.2.2 to access host machine
    } else if (Platform.isIOS) {
      return 'http://localhost:5000/api'; // iOS simulator uses localhost
    } else {
      return 'http://localhost:5000/api'; // Other platforms use localhost
    }
  }

  // Get default profile image
  static String getDefaultProfileImage() {
    return 'assets/default_profile.png';
  }

  final storage = const FlutterSecureStorage();

  // Authentication
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Store the token
        await storage.write(key: 'token', value: data['token']);
        return {'success': true, 'data': data};
      } else {
        // Try to parse error message from response
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Login failed',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in login', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in login', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Login error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error during login: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> socialLoginWithGoogle(String idToken) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/social/google'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'idToken': idToken}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await storage.write(key: 'token', value: data['token']);
        return {'success': true, 'data': data};
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Google login failed',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in Google login', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in Google login', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Google login error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error during Google login: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> socialLoginWithFacebook(
    String accessToken,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/social/facebook'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'accessToken': accessToken}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await storage.write(key: 'token', value: data['token']);
        return {'success': true, 'data': data};
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Facebook login failed',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in Facebook login', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in Facebook login', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Facebook login error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error during Facebook login: ${e.toString()}',
      };
    }
  }

  /// Exchange Firebase ID token with backend for app JWT/session.
  Future<Map<String, dynamic>> socialLoginWithFirebase(String idToken) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/social/firebase'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'idToken': idToken}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await storage.write(key: 'token', value: data['token']);
        return {'success': true, 'data': data};
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Social login failed',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in socialLoginWithFirebase', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on http.ClientException catch (e, stackTrace) {
      // Common on web when the browser blocks the request (CORS) or backend
      // is not reachable. Provide a clearer actionable message.
      _log.severe(
        'HTTP client error in socialLoginWithFirebase',
        e,
        stackTrace,
      );
      final err = e.toString();
      if (kIsWeb && err.contains('Failed to fetch')) {
        return {
          'success': false,
          'message':
              'Failed to fetch $baseUrl. This usually means the backend is not running, the port is blocked, or CORS is not configured to allow requests from ${Uri.base.origin}. Make sure the backend server is running on port 5000 and add ${Uri.base.origin} to the backend CORS/allowed origins.',
        };
      }
      return {'success': false, 'message': 'Network error: $err'};
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in socialLoginWithFirebase', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('socialLoginWithFirebase error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error during social login: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String gender,
    required String occupation,
    File? profilePhoto,
    XFile? webImage,
  }) async {
    try {
      // Check if running on web platform
      if (kIsWeb) {
        // For web platform, we need to handle file upload differently
        final uri = Uri.parse('$baseUrl/auth/register');
        final request = http.MultipartRequest('POST', uri);

        // Add text fields
        request.fields['name'] = name;
        request.fields['email'] = email;
        request.fields['password'] = password;
        request.fields['gender'] = gender;
        request.fields['occupation'] = occupation;

        // Add file if provided for web
        if (webImage != null) {
          final bytes = await webImage.readAsBytes();
          final file = http.MultipartFile.fromBytes(
            'profilePhoto',
            bytes,
            filename: webImage.name,
            contentType: MediaType(
              'image',
              webImage.name.split('.').last.toLowerCase(),
            ),
          );
          request.files.add(file);
        }

        // Send the request with timeout
        final streamedResponse = await request.send().timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException(
              'Connection timed out. Please check your internet connection.',
            );
          },
        );

        final response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 201) {
          final data = jsonDecode(response.body);
          return {'success': true, 'data': data};
        } else {
          try {
            final data = jsonDecode(response.body);
            return {
              'success': false,
              'message': data['message'] ?? 'Registration failed',
            };
          } catch (e) {
            return {
              'success': false,
              'message': 'Server error: ${response.statusCode}',
            };
          }
        }
      } else {
        // For mobile platforms, use MultipartRequest for file upload
        final uri = Uri.parse('$baseUrl/auth/register');
        final request = http.MultipartRequest('POST', uri);

        // Add text fields
        request.fields['name'] = name;
        request.fields['email'] = email;
        request.fields['password'] = password;
        request.fields['gender'] = gender;
        request.fields['occupation'] = occupation;

        // Add file if provided
        if (profilePhoto != null) {
          final fileExtension = profilePhoto.path.split('.').last.toLowerCase();
          final file = await http.MultipartFile.fromPath(
            'profilePhoto',
            profilePhoto.path,
            contentType: MediaType('image', fileExtension),
          );
          request.files.add(file);
        }

        // Set timeout for the request
        request.headers['Connection'] = 'keep-alive';

        // Send the request with timeout
        final streamedResponse = await request.send().timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException(
              'Connection timed out. Please check your internet connection.',
            );
          },
        );

        final response = await http.Response.fromStream(streamedResponse);

        // Handle response
        if (response.statusCode == 201) {
          final data = jsonDecode(response.body);
          return {'success': true, 'data': data};
        } else {
          // Try to parse error message from response
          try {
            final data = jsonDecode(response.body);
            return {
              'success': false,
              'message': data['message'] ?? 'Registration failed',
            };
          } catch (e) {
            return {
              'success': false,
              'message': 'Server error: ${response.statusCode}',
            };
          }
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in registration', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in registration', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Registration error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error during registration: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/forgotpassword'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        // Try to parse error message from response
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to send reset link',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in forgot password', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in forgot password', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Forgot password error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error sending reset link: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> resetPassword(
    String token,
    String password,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/auth/resetpassword/$token'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'password': password}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        // Try to parse error message from response
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to reset password',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in reset password', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in reset password', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Reset password error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error resetting password: ${e.toString()}',
      };
    }
  }

  // Profile Management
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final token = await storage.read(key: 'token');
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated. Please login again.',
        };
      }

      final response = await http
          .get(
            Uri.parse('$baseUrl/user/profile'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        // Try to parse error message from response
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to get profile',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in get user profile', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in get user profile', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Profile error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error getting profile: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> userData,
  ) async {
    try {
      final token = await storage.read(key: 'token');
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated. Please login again.',
        };
      }

      final response = await http
          .put(
            Uri.parse('$baseUrl/user/update-profile'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(userData),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(
                'Connection timed out. Please check your internet connection.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        // Try to parse error message from response
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to update profile',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in update profile', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in update profile', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Profile update error', e, stackTrace);
      return {
        'success': false,
        'message': 'Error updating profile: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> updateProfileWithImage({
    required Map<String, dynamic> userData,
    File? profilePhoto,
    XFile? webImage,
  }) async {
    try {
      final token = await storage.read(key: 'token');
      if (token == null) {
        return {
          'success': false,
          'message': 'Not authenticated. Please login again.',
        };
      }

      // Check if running on web platform
      if (kIsWeb) {
        // For web platform, we need to handle file upload differently
        final uri = Uri.parse('$baseUrl/user/update-profile');
        final request = http.MultipartRequest('PUT', uri);

        // Add text fields
        userData.forEach((key, value) {
          if (value != null) {
            request.fields[key] = value.toString();
          }
        });

        // Add authorization header
        request.headers['Authorization'] = 'Bearer $token';

        // Add file if provided for web
        if (webImage != null) {
          final bytes = await webImage.readAsBytes();
          final file = http.MultipartFile.fromBytes(
            'profilePhoto',
            bytes,
            filename: webImage.name,
            contentType: MediaType(
              'image',
              webImage.name.split('.').last.toLowerCase(),
            ),
          );
          request.files.add(file);
        }

        // Send the request with timeout
        final streamedResponse = await request.send().timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException(
              'Connection timed out. Please check your internet connection.',
            );
          },
        );

        final response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return {'success': true, 'data': data};
        } else {
          try {
            final data = jsonDecode(response.body);
            return {
              'success': false,
              'message': data['message'] ?? 'Profile update failed',
            };
          } catch (e) {
            return {
              'success': false,
              'message': 'Server error: ${response.statusCode}',
            };
          }
        }
      } else {
        // For mobile platforms, use MultipartRequest for file upload
        final uri = Uri.parse('$baseUrl/user/update-profile');
        final request = http.MultipartRequest('PUT', uri);

        // Add text fields
        userData.forEach((key, value) {
          if (value != null) {
            request.fields[key] = value.toString();
          }
        });

        // Add authorization header
        request.headers['Authorization'] = 'Bearer $token';

        // Add file if provided
        if (profilePhoto != null) {
          final fileExtension = profilePhoto.path.split('.').last.toLowerCase();
          final file = await http.MultipartFile.fromPath(
            'profilePhoto',
            profilePhoto.path,
            contentType: MediaType('image', fileExtension),
          );
          request.files.add(file);
        }

        // Set timeout for the request
        request.headers['Connection'] = 'keep-alive';

        // Send the request with timeout
        final streamedResponse = await request.send().timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException(
              'Connection timed out. Please check your internet connection.',
            );
          },
        );

        final response = await http.Response.fromStream(streamedResponse);

        // Handle response
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return {'success': true, 'data': data};
        } else {
          // Try to parse error message from response
          try {
            final data = jsonDecode(response.body);
            return {
              'success': false,
              'message': data['message'] ?? 'Profile update failed',
            };
          } catch (e) {
            return {
              'success': false,
              'message': 'Server error: ${response.statusCode}',
            };
          }
        }
      }
    } on SocketException catch (e, stackTrace) {
      _log.severe('Network error in update profile with image', e, stackTrace);
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    } on TimeoutException catch (e, stackTrace) {
      _log.severe('Timeout error in update profile with image', e, stackTrace);
      return {
        'success': false,
        'message': 'Connection timed out. Please try again.',
      };
    } catch (e, stackTrace) {
      _log.severe('Profile update error with image', e, stackTrace);
      return {
        'success': false,
        'message': 'Error updating profile: ${e.toString()}',
      };
    }
  }

  // Token Management
  Future<String?> getToken() async {
    return await storage.read(key: 'token');
  }

  Future<void> logout() async {
    await storage.delete(key: 'token');
  }
}
