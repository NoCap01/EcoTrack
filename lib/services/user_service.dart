import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection reference
  CollectionReference get _usersCollection => _firestore.collection('users');

  // Create a new user document in Firestore
  Future<void> createUser(UserModel user) async {
    debugPrint('UserService: Creating user document for ${user.uid}');
    try {
      await _usersCollection.doc(user.uid).set(user.toMap());
      debugPrint('UserService: User document created successfully');
    } catch (e) {
      debugPrint('UserService: Error creating user: $e');
      rethrow;
    }
  }

  // Get user data from Firestore
  Future<UserModel?> getUser(String uid) async {
    debugPrint('UserService: Fetching user document for $uid');
    try {
      final doc = await _usersCollection.doc(uid).get();
      if (doc.exists) {
        debugPrint('UserService: User document found');
        return UserModel.fromDocument(doc);
      }
      debugPrint('UserService: No user document found');
      return null;
    } catch (e) {
      debugPrint('UserService: Error getting user: $e');
      rethrow;
    }
  }

  // Update user data in Firestore
  Future<void> updateUser(UserModel user) async {
    debugPrint('UserService: Updating user document for ${user.uid}');
    try {
      await _usersCollection.doc(user.uid).update(user.toMap());
      debugPrint('UserService: User document updated successfully');
    } catch (e) {
      debugPrint('UserService: Error updating user: $e');
      rethrow;
    }
  }

  // Update a specific field in the user document
  Future<void> updateUserField(String uid, String field, dynamic value) async {
    debugPrint('UserService: Updating field "$field" for user $uid');
    try {
      await _usersCollection.doc(uid).update({field: value});
      debugPrint('UserService: Field updated successfully');
    } catch (e) {
      debugPrint('UserService: Error updating user field: $e');
      rethrow;
    }
  }

  // Upload profile image to Firebase Storage and update user document
  Future<String> uploadProfileImage(String uid, File imageFile) async {
    try {
      debugPrint('UserService: Starting profile image upload for user $uid');

      final bytes = await imageFile.readAsBytes();
      if (bytes.isEmpty) {
        throw 'Image file is empty';
      }

      debugPrint('UserService: File size: ${bytes.length} bytes');

      // Create a direct reference to the profile image
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'profile_${uid}_$timestamp.jpg';
      final imageRef = _storage.ref().child('profileImages/$fileName');

      // Upload with proper metadata for web compatibility
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        cacheControl: 'max-age=3600',
        customMetadata: {
          'userId': uid,
          'uploadTime': DateTime.now().toIso8601String(),
          'platform': kIsWeb ? 'web' : 'mobile',
        },
      );

      debugPrint('UserService: Starting file upload to ${imageRef.fullPath}');
      
      // Use putData for both web and mobile compatibility
      final uploadTask = imageRef.putData(bytes, metadata);
      
      // Wait for upload completion with timeout for web
      final snapshot = await uploadTask.timeout(
        const Duration(minutes: 2),
        onTimeout: () => throw 'Upload timeout - please try again',
      );
      
      if (snapshot.state == TaskState.success) {
        final downloadUrl = await imageRef.getDownloadURL();
        debugPrint('UserService: Upload successful, URL: $downloadUrl');

        // Update the user's profile image URL in Firestore
        await updateUserField(uid, 'profileImageUrl', downloadUrl);

        debugPrint('UserService: Profile image upload completed successfully');
        return downloadUrl;
      } else {
        throw 'Upload failed with state: ${snapshot.state}';
      }
    } catch (e) {
      debugPrint('UserService: Error uploading profile image: $e');
      debugPrint('UserService: Error type: ${e.runtimeType}');
      
      // Provide more specific error messages for web
      if (kIsWeb && e.toString().contains('network')) {
        throw 'Network error on web. Please check your connection and try again.';
      }
      
      rethrow;
    }
  }

  // Stream of user data changes
  Stream<UserModel> userStream(String uid) {
    return _usersCollection.doc(uid).snapshots().map((doc) {
      return UserModel.fromDocument(doc);
    });
  }
}
