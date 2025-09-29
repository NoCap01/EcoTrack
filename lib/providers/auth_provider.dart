import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:flutter_image_compress/flutter_image_compress.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated }

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  AuthStatus _status = AuthStatus.uninitialized;
  User? _firebaseUser;
  UserModel? _user;
  String? _error;
  bool _loading = false;
  bool _initialized = false;

  // Getters
  AuthStatus get status => _status;
  User? get firebaseUser => _firebaseUser;
  UserModel? get user => _user;
  String? get error => _error;
  bool get loading => _loading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isInitialized => _initialized;

  // Constructor with immediate initialization
  AuthProvider() {
    _initializeAuth();
  }

  // Initialize auth state
  Future<void> _initializeAuth() async {
    try {
      debugPrint('AuthProvider: Starting initialization...');

      // Wait for the current auth state
      _firebaseUser = _authService.currentUser;

      if (_firebaseUser != null) {
        // Get initial user data
        try {
          final userData = await _userService.getUser(_firebaseUser!.uid);
          _user = userData;
          _status = AuthStatus.authenticated;
          debugPrint('AuthProvider: Initialized with authenticated user');
        } catch (e) {
          debugPrint('AuthProvider: Error getting initial user data: $e');
          _status = AuthStatus.unauthenticated;
        }
      } else {
        _status = AuthStatus.unauthenticated;
        debugPrint('AuthProvider: Initialized with no user');
      }

      // Set up auth state listener after initial state is set
      _authService.authStateChanges.listen(_onAuthStateChanged);

      _initialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('AuthProvider: Error during initialization: $e');
      _status = AuthStatus.unauthenticated;
      _initialized = true;
      notifyListeners();
    }
  }

  // Handle auth state changes
  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    try {
      if (firebaseUser == null) {
        _status = AuthStatus.unauthenticated;
        _firebaseUser = null;
        _user = null;
        debugPrint('AuthProvider: State changed - User signed out');
      } else {
        _firebaseUser = firebaseUser;

        try {
          final userData = await _userService.getUser(firebaseUser.uid);
          if (userData != null) {
            _user = userData;
            _status = AuthStatus.authenticated;
            debugPrint('AuthProvider: State changed - User authenticated');
          } else {
            debugPrint('AuthProvider: Creating new user document...');
            final newUser = UserModel(
              uid: firebaseUser.uid,
              email: firebaseUser.email!,
              displayName:
                  firebaseUser.displayName ?? firebaseUser.email!.split('@')[0],
              profileImageUrl: firebaseUser.photoURL,
              createdAt: DateTime.now(),
            );
            await _userService.createUser(newUser);
            _user = newUser;
            _status = AuthStatus.authenticated;
          }
        } catch (e) {
          debugPrint('AuthProvider: Error handling auth state change: $e');
          _status = AuthStatus.unauthenticated;
        }
      }
    } catch (e) {
      debugPrint('AuthProvider: Unexpected error in auth state change: $e');
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // Test Firebase connectivity
  Future<void> testFirebaseConnection() async {
    try {
      debugPrint('🔍 Testing Firebase connection...');
      
      // Test Firestore connection
      await FirebaseFirestore.instance.collection('test').limit(1).get();
      debugPrint('✅ Firestore connection successful');
      
      // Test Auth connection by checking current user
      final currentUser = FirebaseAuth.instance.currentUser;
      debugPrint('✅ Firebase Auth accessible, current user: ${currentUser?.uid ?? 'none'}');
      
    } catch (e) {
      debugPrint('❌ Firebase connection test failed: $e');
    }
  }

  // Sign in with email and password
  Future<bool> signIn(String email, String password) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

      debugPrint('🔑 Attempting to sign in with email: $email');

      // Test Firebase connection first
      await testFirebaseConnection();

      // Add input validation
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email and password cannot be empty');
      }

      debugPrint('🔑 Calling AuthService.signInWithEmailAndPassword...');
      // Sign in with email and password
      final userCredential =
          await _authService.signInWithEmailAndPassword(email, password);
      debugPrint('🔑 AuthService call completed successfully');

      if (userCredential.user != null) {
        debugPrint(
            '✅ Sign in successful for user: ${userCredential.user!.uid}');
        return true;
      } else {
        debugPrint('❌ Sign in failed: No user returned');
        _error = 'Authentication failed. Please try again.';
        return false;
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('🔥 Firebase Auth Exception:');
      debugPrint('   Code: ${e.code}');
      debugPrint('   Message: ${e.message}');
      debugPrint('   Email: $email');
      debugPrint('   Stack trace: ${e.stackTrace}');

      // Handle plugin errors more gracefully
      if (e.code == 'sign-in-success-with-error' || (e.code == 'plugin-error' && FirebaseAuth.instance.currentUser != null)) {
        debugPrint('✅ Sign in succeeded despite plugin error');
        _loading = false;
        notifyListeners();
        return true;
      }

      _error = _authService.getErrorMessage(e);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      debugPrint('❌ Unexpected error during sign in:');
      debugPrint('   Error: $e');
      debugPrint('   Stack trace: $stackTrace');

      _error =
          'An unexpected error occurred. Please try again later. \nError: ${e.toString()}';
      _loading = false;
      notifyListeners();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // Register with email and password
  Future<bool> register(
    String email,
    String password, {
    String? displayName,
  }) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

      debugPrint('🔑 Attempting to register with email: $email');
      debugPrint('🔑 Calling AuthService.registerWithEmailAndPassword...');
      final result = await _authService.registerWithEmailAndPassword(
        email,
        password,
        displayName: displayName,
      );
      debugPrint('🔑 AuthService registration call completed successfully');

      if (result.user == null) {
        _error = 'Registration failed: User creation unsuccessful';
        _loading = false;
        notifyListeners();
        return false;
      }

      debugPrint('Registration successful');
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint(
          'Firebase Auth Exception during registration: ${e.code} - ${e.message}');
      
      // Handle plugin errors more gracefully
      if (e.code == 'registration-success-with-error' || (e.code == 'plugin-error' && FirebaseAuth.instance.currentUser != null)) {
        debugPrint('✅ Registration succeeded despite plugin error');
        _loading = false;
        notifyListeners();
        return true;
      }

      _error = _authService.getErrorMessage(e);
      _loading = false;
      notifyListeners();
      return false;
    } catch (e, stackTrace) {
      debugPrint('Unexpected error during registration: $e');
      debugPrint('Stack trace: $stackTrace');
      _error = 'Registration failed: ${e.toString()}';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (e) {
      _error = 'Error signing out.';
      notifyListeners();
    }
  }

  // Generate a new avatar for the user
  Future<bool> generateNewAvatar({String? name}) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

      if (_user != null) {
        debugPrint('🎨 Generating new avatar for user: ${_user!.uid}');
        
        final avatarUrl = await _authService.generateNewAvatar(
          _user!.uid,
          name: name ?? _user!.displayName,
        );

        debugPrint('🎨 Avatar generated: $avatarUrl');

        // Update local user model
        _user = _user!.copyWith(profileImageUrl: avatarUrl);

        // Force refresh to ensure UI updates
        await refreshUser();

        _loading = false;
        notifyListeners();
        return true;
      }

      _error = 'User not found';
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('❌ Error generating avatar: $e');
      _error = 'Error generating avatar: ${e.toString()}';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  // Upload profile image with optimized compression
  Future<String?> uploadProfileImage(String uid, File imageFile) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

      // Get file size in MB
      final fileSize = await imageFile.length();
      final fileSizeInMB = fileSize / (1024 * 1024);

      // If file size is greater than 2MB, compress it further
      if (fileSizeInMB > 2) {
        final dir = await path_provider.getTemporaryDirectory();
        final targetPath = '${dir.absolute.path}/compressed_profile.jpg';

        final compressedFile = await FlutterImageCompress.compressAndGetFile(
          imageFile.absolute.path,
          targetPath,
          quality: 60,
          minWidth: 800,
          minHeight: 800,
        );

        if (compressedFile != null) {
          imageFile = File(compressedFile.path);
        }
      }

      final downloadUrl = await _userService.uploadProfileImage(uid, imageFile);

      _loading = false;
      notifyListeners();
      return downloadUrl;
    } catch (e) {
      _error = 'Error uploading profile image: ${e.toString()}';
      _loading = false;
      notifyListeners();
      return null;
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    String? displayName,
    String? profileImageUrl,
  }) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

      if (_user != null && _firebaseUser != null) {
        // Update Firebase Auth first with error handling
        if (displayName != null) {
          try {
            await _firebaseUser!.updateDisplayName(displayName);
            debugPrint('✅ Display name updated successfully');
          } catch (e) {
            debugPrint('⚠️ Error updating display name: $e');
            // Continue with Firestore update even if Firebase Auth update fails
          }
        }
        if (profileImageUrl != null) {
          try {
            await _firebaseUser!.updatePhotoURL(profileImageUrl);
            debugPrint('✅ Photo URL updated successfully');
          } catch (e) {
            debugPrint('⚠️ Error updating photo URL: $e');
            // Continue with Firestore update even if Firebase Auth update fails
          }
        }

        // Then update Firestore
        final updatedUser = _user!.copyWith(
          displayName: displayName ?? _user!.displayName,
          profileImageUrl: profileImageUrl ?? _user!.profileImageUrl,
        );

        await _userService.updateUser(updatedUser);

        // Update local state
        _user = updatedUser;

        // Safely reload Firebase user and refresh local data
        try {
          await _firebaseUser!.reload();
          debugPrint('✅ Firebase user reloaded successfully');
        } catch (e) {
          debugPrint('⚠️ Error reloading Firebase user: $e');
        }

        // Force a refresh to ensure everything is in sync
        await refreshUser();

        _loading = false;
        notifyListeners();
        return true;
      }

      _error = 'User not found';
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      _error = 'Error updating profile: ${e.toString()}';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh user data
  Future<void> refreshUser() async {
    try {
      if (_user != null) {
        final userData = await _userService.getUser(_user!.uid);
        if (userData != null) {
          _user = userData;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error refreshing user data: $e');
    }
  }
}
