import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'user_service.dart';
import 'avatar_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  // Auth state changes stream
  Stream<User?> get authStateChanges {
    debugPrint('AuthService: Setting up auth state changes stream');
    return _auth.authStateChanges();
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    debugPrint('🔐 AuthService: Attempting sign in for email: $email');

    try {
      // Validate input
      if (email.isEmpty || password.isEmpty) {
        throw FirebaseAuthException(
          code: 'invalid-email',
          message: 'Email and password cannot be empty',
        );
      }

      debugPrint('🔑 Calling Firebase signInWithEmailAndPassword...');
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user == null) {
        debugPrint('❌ AuthService: Sign in succeeded but user is null');
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'No user found with these credentials',
        );
      }

      debugPrint(
          '✅ AuthService: Firebase auth successful for user: ${userCredential.user!.uid}');

      try {
        // Check if user exists in Firestore, if not create a user document
        debugPrint('📝 AuthService: Checking Firestore for user document...');
        final userData = await _userService.getUser(userCredential.user!.uid);

        if (userData == null) {
          debugPrint(
              '📝 AuthService: No existing user document, creating new one...');
          // Create user document if it doesn't exist
          final newUser = UserModel(
            uid: userCredential.user!.uid,
            email: userCredential.user!.email ?? email,
            displayName:
                userCredential.user!.displayName ?? email.split('@').first,
            profileImageUrl: userCredential.user!.photoURL ??
                AvatarService.generateAvatarFromName(email.split('@').first),
            createdAt: DateTime.now(),
          );

          await _userService.createUser(newUser);
          debugPrint('✅ AuthService: New user document created successfully');
        } else {
          debugPrint('✅ AuthService: Found existing user document');
        }
      } catch (e) {
        // Log the error but don't fail the sign-in if Firestore operations fail
        debugPrint('⚠️ AuthService: Error during Firestore operations: $e');
        debugPrint('Stack trace: ${e is Error ? e.stackTrace : ''}');
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('🔥 Firebase Auth Exception:');
      debugPrint('   Code: ${e.code}');
      debugPrint('   Message: ${e.message}');
      debugPrint('   Email: $email');
      debugPrint('   Stack trace: ${e.stackTrace}');
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('❌ Unexpected error during sign in:');
      debugPrint('   Error: $e');
      debugPrint('   Type: ${e.runtimeType}');
      debugPrint('   Stack trace: $stackTrace');

      // Handle specific Firebase Auth plugin errors
      String errorMessage = 'Failed to sign in: ${e.toString()}';
      String errorCode = 'sign-in-failed';

      if (e.toString().contains('PigeonUserDetails') || e.toString().contains('PigeonUserInfo')) {
        // This is a known Firebase Auth plugin serialization issue
        // Check if the user was actually authenticated despite the error
        if (_auth.currentUser != null) {
          debugPrint('✅ Sign in actually succeeded despite serialization error');
          // Throw a special exception that the provider can catch and handle
          throw FirebaseAuthException(
            code: 'sign-in-success-with-error',
            message: 'Authentication succeeded but with plugin error',
          );
        }
        errorMessage = 'Authentication plugin error. Please try again or restart the app.';
        errorCode = 'plugin-error';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection.';
        errorCode = 'network-request-failed';
      } else if (e.toString().contains('permission')) {
        errorMessage = 'Permission denied. Please check Firebase configuration.';
        errorCode = 'permission-denied';
      } else if (e.toString().contains('not-found')) {
        errorMessage = 'Firebase project not found. Please check configuration.';
        errorCode = 'project-not-found';
      }

      // Wrap the error in a FirebaseAuthException if it isn't already one
      if (e is! FirebaseAuthException) {
        throw FirebaseAuthException(
          code: errorCode,
          message: errorMessage,
        );
      }
      rethrow;
    }
  }

  // Register with email and password
  Future<UserCredential> registerWithEmailAndPassword(
    String email,
    String password, {
    String? displayName,
  }) async {
    try {
      // Input validation
      if (email.isEmpty || password.isEmpty) {
        throw FirebaseAuthException(
          code: 'invalid-input',
          message: 'Email and password cannot be empty',
        );
      }

      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user == null) {
        throw FirebaseAuthException(
          code: 'user-creation-failed',
          message: 'Failed to create user account',
        );
      }

      try {
        final name = displayName?.trim() ?? email.split('@').first;

        // Generate avatar URL based on the user's name
        final avatarUrl = AvatarService.generateAvatarFromName(name);

        // Create user document in Firestore
        final user = UserModel(
          uid: userCredential.user!.uid,
          email: userCredential.user!.email!,
          displayName: name,
          profileImageUrl: avatarUrl,
          createdAt: DateTime.now(),
        );

        await _userService.createUser(user);

        // Update Firebase Auth user profile safely
        try {
          await userCredential.user!.updateDisplayName(name);
          debugPrint('✅ Display name updated successfully');
        } catch (e) {
          debugPrint('⚠️ Error updating display name: $e');
        }

        try {
          await userCredential.user!.updatePhotoURL(avatarUrl);
          debugPrint('✅ Photo URL updated successfully');
        } catch (e) {
          debugPrint('⚠️ Error updating photo URL: $e');
        }

        // Wait for Firebase Auth to reflect the changes
        try {
          await userCredential.user!.reload();
          debugPrint('✅ User profile reloaded successfully');
        } catch (e) {
          debugPrint('⚠️ Error reloading user profile: $e');
        }

        return userCredential;
      } catch (e) {
        debugPrint('Error during user setup: $e');
        // If user document creation fails, delete the Auth user to maintain consistency
        await userCredential.user?.delete();
        rethrow;
      }
    } on FirebaseAuthException catch (e) {
      debugPrint(
          'Firebase Auth Exception during registration: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Unexpected error during registration: $e');
      debugPrint('Error type: ${e.runtimeType}');
      
      // Handle specific Firebase Auth plugin errors
      String errorMessage = 'Registration failed: ${e.toString()}';
      String errorCode = 'registration-failed';

      if (e.toString().contains('PigeonUserDetails') || e.toString().contains('PigeonUserInfo')) {
        // This is a known Firebase Auth plugin serialization issue
        // Check if the user was actually created despite the error
        if (_auth.currentUser != null) {
          debugPrint('✅ Registration actually succeeded despite serialization error');
          // Throw a special exception that the provider can catch and handle
          throw FirebaseAuthException(
            code: 'registration-success-with-error',
            message: 'Registration succeeded but with plugin error',
          );
        }
        errorMessage = 'Authentication plugin error. Please try again or restart the app.';
        errorCode = 'plugin-error';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection.';
        errorCode = 'network-request-failed';
      } else if (e.toString().contains('permission')) {
        errorMessage = 'Permission denied. Please check Firebase configuration.';
        errorCode = 'permission-denied';
      } else if (e.toString().contains('not-found')) {
        errorMessage = 'Firebase project not found. Please check configuration.';
        errorCode = 'project-not-found';
      }

      throw FirebaseAuthException(
        code: errorCode,
        message: errorMessage,
      );
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Error signing out: $e');
      rethrow;
    }
  }

  // Generate a new avatar for the user
  Future<String> generateNewAvatar(String uid, {String? name}) async {
    try {
      // Generate avatar URL based on the user's name
      final avatarUrl = AvatarService.generateAvatarFromName(name ?? '');

      // Update user document in Firestore
      await _userService.updateUserField(uid, 'profileImageUrl', avatarUrl);

      // Update Firebase Auth user profile safely
      if (currentUser != null) {
        try {
          await currentUser!.updatePhotoURL(avatarUrl);
          debugPrint('✅ Avatar URL updated in Firebase Auth');
        } catch (e) {
          debugPrint('⚠️ Error updating avatar URL in Firebase Auth: $e');
          // Continue even if Firebase Auth update fails
        }
      }

      return avatarUrl;
    } catch (e) {
      debugPrint('Error generating avatar: $e');
      rethrow;
    }
  }

  // Get error message from FirebaseAuthException
  String getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'The email address is already in use.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled in Firebase console.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with the same email address but different sign-in credentials.';
      case 'invalid-credential':
        return 'The credential is malformed or has expired.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection and try again.';
      case 'sign-in-success-with-error':
      case 'registration-success-with-error':
        return 'Authentication completed successfully.';
      case 'plugin-error':
        return 'Authentication plugin error. Please try again or restart the app.';
      default:
        return 'An error occurred (${e.code}). Please try again.';
    }
  }
}
