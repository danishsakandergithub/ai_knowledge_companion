import 'package:hive_flutter/hive_flutter.dart';
import 'package:file_picker/file_picker.dart';

class ProfileManager {
  static final ProfileManager _instance = ProfileManager._internal();
  factory ProfileManager() => _instance;
  ProfileManager._internal();

  final String _boxName = "userProfileBox";
  late Box _box;

  String? _userName;
  String? _profileImagePath;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
    _loadData();
  }

  void _loadData() {
    _userName = _box.get("userName");
    _profileImagePath = _box.get("profileImagePath");
  }

  String? get userName => _userName;
  String? get profileImagePath => _profileImagePath;

  Future<void> setUserName(String name) async {
    _userName = name;
    await _box.put("userName", name);
  }

  Future<void> setProfileImagePath(String path) async {
    _profileImagePath = path;
    await _box.put("profileImagePath", path);
  }

  Future<void> pickAndSetProfileImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      await setProfileImagePath(result.files.single.path!);
    }
  }
}
