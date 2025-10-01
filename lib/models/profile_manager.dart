import 'package:hive_flutter/hive_flutter.dart';
import 'package:file_picker/file_picker.dart';

class ProfileManager {
  static final ProfileManager _instance = ProfileManager._internal();
  factory ProfileManager() => _instance;
  ProfileManager._internal();

  static const String _boxName = "userProfileBox";
  late Box _box;

  String? _userName;
  String? _profileImagePath;

  /// Initialize Hive and open profile box
  static Future<void> init() async {
    await Hive.initFlutter();
    _instance._box = await Hive.openBox(_boxName);
    _instance._loadData();
  }

  void _loadData() {
    _userName = _box.get("userName");
    _profileImagePath = _box.get("profileImagePath");
  }

  // Getters
  String? get userName => _userName;
  String? get profileImagePath => _profileImagePath;

  // Setters
  Future<void> setUserName(String name) async {
    _userName = name;
    await _box.put("userName", name);
  }

  Future<void> setProfileImagePath(String path) async {
    _profileImagePath = path;
    await _box.put("profileImagePath", path);
  }

  // Pick image from file picker and save
  Future<void> pickAndSetProfileImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      await setProfileImagePath(result.files.single.path!);
    }
  }
}
