import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ProfileStore {
  Future<String?> readPhotoPath();
  Future<void> writePhotoPath(String path);
  Future<void> removePhotoPath();
  Future<void> clearSession();
}

class SharedPreferencesProfileStore implements ProfileStore {
  static const _photoPathKey = 'profile_image_path';
  static const _sessionKeys = {
    'session_auth_token',
    'session_user_id',
    'session_role',
    'session_is_logged_in',
  };

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<String?> readPhotoPath() => _preferences.getString(_photoPathKey);

  @override
  Future<void> writePhotoPath(String path) =>
      _preferences.setString(_photoPathKey, path);

  @override
  Future<void> removePhotoPath() => _preferences.remove(_photoPathKey);

  @override
  Future<void> clearSession() async {
    for (final key in _sessionKeys) {
      await _preferences.remove(key);
    }
  }
}

abstract interface class ProfileImagePicker {
  Future<XFile?> pick(ImageSource source);
  Future<XFile?> recoverLostImage();
}

class DeviceProfileImagePicker implements ProfileImagePicker {
  DeviceProfileImagePicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<XFile?> pick(ImageSource source) => _picker.pickImage(
    source: source,
    imageQuality: 88,
    maxWidth: 1600,
    requestFullMetadata: false,
  );

  @override
  Future<XFile?> recoverLostImage() async {
    final response = await _picker.retrieveLostData();
    if (response.isEmpty || response.exception != null) return null;
    return response.file;
  }
}

abstract interface class ProfileImageFileStore {
  Future<String> persist(XFile image);
}

class ApplicationProfileImageFileStore implements ProfileImageFileStore {
  @override
  Future<String> persist(XFile image) async {
    final supportDirectory = await getApplicationSupportDirectory();
    final profileDirectory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}profile',
    );
    await profileDirectory.create(recursive: true);

    final destination =
        '${profileDirectory.path}${Platform.pathSeparator}profile_avatar';
    await image.saveTo(destination);
    return destination;
  }
}
