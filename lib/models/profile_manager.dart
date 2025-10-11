import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ProfileManager {
  static final ProfileManager _instance = ProfileManager._internal();
  factory ProfileManager() => _instance;
  ProfileManager._internal();

  String? _userName;
  String? _profileImageUrl;

  // Getters
  String? get userName => _userName;
  String? get profileImageUrl => _profileImageUrl;

  // Get UID from Firebase
  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  /// Initialize: fetch from Supabase
  static Future<void> init() async {
    await _instance._fetchFromSupabase();
  }

  Future<void> _fetchFromSupabase() async {
    final uid = _currentUserId;
    if (uid == null) {
      print('⚠️ No user logged in');
      return;
    }

    try {
      final response = await Supabase.instance.client
          .from("personal_info")
          .select()
          .eq("user_id", uid)
          .maybeSingle();

      if (response != null) {
        _userName = response["name"];
        _profileImageUrl = response["profile_image_url"];
        print('✅ Profile loaded: $_userName');
      } else {
        print('ℹ️ No profile found for user $uid');
      }
    } catch (e) {
      print('❌ Error fetching profile: $e');
      rethrow;
    }
  }

  Future<void> setUserName(String name) async {
    final uid = _currentUserId;
    if (uid == null) {
      throw Exception('No user logged in');
    }

    _userName = name;

    try {
      await Supabase.instance.client.from("personal_info").upsert({
        "user_id": uid,
        "name": name,
        "profile_image_url": _profileImageUrl,
      });
      print('✅ Name updated: $name');
    } catch (e) {
      print('❌ Error updating name: $e');
      rethrow;
    }
  }

  Future<void> pickAndSetProfileImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: kIsWeb, // Important: Get bytes for web
    );

    final uid = _currentUserId;

    if (result == null || result.files.single.bytes == null && result.files.single.path == null) {
      print('⚠️ No file selected');
      return;
    }

    if (uid == null) {
      throw Exception('No user logged in');
    }

    try {
      final file = result.files.single;
      final filePath = "$uid/profile.jpg";

      print('📤 Uploading image...');

      // Upload based on platform
      if (kIsWeb) {
        // Web: Use bytes
        if (file.bytes == null) {
          throw Exception('No file data available');
        }

        await Supabase.instance.client.storage.from("userProfilePic").uploadBinary(
          filePath,
          file.bytes!,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
      } else {
        // Mobile/Desktop: Use file path
        if (file.path == null) {
          throw Exception('No file path available');
        }

        final ioFile = File(file.path!);
        await Supabase.instance.client.storage.from("userProfilePic").upload(
          filePath,
          ioFile,
          fileOptions: const FileOptions(upsert: true),
        );
      }

      // Get public URL
      final publicUrl = Supabase.instance.client.storage
          .from("userProfilePic")
          .getPublicUrl(filePath);

      _profileImageUrl = publicUrl;

      // Save to database
      await Supabase.instance.client.from("personal_info").upsert({
        "user_id": uid,
        "name": _userName,
        "profile_image_url": publicUrl,
      });

      print('✅ Profile image updated: $publicUrl');
    } catch (e) {
      print('❌ Error updating profile image: $e');
      rethrow;
    }
  }

  /// Clear in-memory profile data (call after logout)
  void clear() {
    _userName = null;
    _profileImageUrl = null;
  }
}